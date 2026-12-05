function out = demovideo(demo, out, opts)
%DEMOVIDEO  Turn a demo into an MP4 video with sound, one frame per game tic (35 frames a second).
%   demovideo('..\saves\run.lmp')          a demo you recorded, writes run.mp4 beside it
%   demovideo('DEMO1')                     a demo inside the WAD, writes DEMO1.mp4 here
%   demovideo(demo, 'C:\path\video.mp4', Wad='C:\path\DOOM.WAD')
%   Options, as Name=Value:
%     Wad           the WAD the demo was recorded with (default: as doom does)
%     Height        video height, 960 by default; the width is 4:3
%     Crf           x264 quality, 18 by default; higher is smaller (28 is about a tenth of the size)
%     ScreenBlocks  view size in the video, 10 (full view with status bar) by default, 0 for the
%                   size saved in the game's settings. It does not change what happens in the game.
%     Label         true (default) writes "MATLAB R20xxx" in Doom's font at the top right
%   The demo is played by the game itself, with no window and no clock, so no frame is lost
%   however slow the computer. Pixels are enlarged as squares, not blurred. Sound: the game's own
%   mixer makes the effects, 315 samples a frame, and Java's software synth plays the music from the
%   game's music calls. This needs ffmpeg on the PATH; without it the video is made by MATLAB's own
%   encoder, softer and silent, and the sound is written beside it as a WAV file.
%
%   Recording a demo:  doom('-warp', '1', '1', '-record', 'run')
%   Play, and press q to stop recording. The game then closes and writes saves\run.lmp.
%   Do not name a demo after a map (e1m1): the game would find the demo instead of the map.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

arguments
    demo
    out = ''
    opts.Wad = ''
    opts.Height (1, 1) double {mustBePositive} = 960
    opts.Crf (1, 1) double = 18
    opts.ScreenBlocks (1, 1) double = 10
    opts.Label (1, 1) logical = true
end

here = fileparts(mfilename('fullpath'));
addpath(here);
vd_path();

demo = char(demo);
wad = char(opts.Wad);
if isempty(wad)
    wad = fullfile(here, '..', '..', 'matlab-doom-ref', 'wad', 'doom1.wad');
    if ~isfile(wad), wad = fullfile(here, '..', 'wad', 'freedoom1.wad'); end
end
assert(isfile(wad), 'demovideo:wad', 'WAD not found: %s', wad);
% The game runs in a temporary folder, so a relative path would point to the wrong place there.
f = dir(wad);
wad = fullfile(f.folder, f.name);

% The game reads the demo from a .lmp file whose name is also its lump name.
work = tempname;
mkdir(work);
programs = java.util.ArrayList();
removeWork = onCleanup(@() cleanUp(work, programs));
if isfile(demo)
    copyfile(demo, fullfile(work, 'VIDDEMO.lmp'));
    [folder, base] = fileparts(demo);
    defaultOut = fullfile(folder, [base '.mp4']);
else
    w = G_NewState();
    W_Init(w, wad);
    assert(W_CheckNumForName(w, upper(demo)) >= 0, 'demovideo:demo', ...
        'No demo file or WAD lump called %s', demo);
    bytes = W_CacheLumpName(w, upper(demo));
    fid = fopen(fullfile(work, 'VIDDEMO.lmp'), 'wb');
    fwrite(fid, bytes, 'uint8');
    fclose(fid);
    defaultOut = fullfile(pwd, [upper(demo) '.mp4']);
end
out = char(out);
if isempty(out), out = defaultOut; end
[outFolder, outBase] = fileparts(out);

height = 2 * round(opts.Height / 2);
width = 2 * round(height * 4 / 3 / 2);
ffmpeg = findFfmpeg();
silent = fullfile(work, 'video.mp4');
if ~isempty(ffmpeg)
    % Each Doom pixel becomes a block of whole pixels (4 wide, 5 high for 960 lines), then the
    % small step to 4:3 is filtered, so edges stay sharp.
    sx = max(1, round(width / 320));
    sy = max(1, round(height / 200));
    filter = sprintf('scale=%d:%d:flags=neighbor,scale=%d:%d:flags=lanczos,setsar=1', ...
        320 * sx, 200 * sy, width, height);
    encoder = startProcess({ffmpeg, '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', ...
        '-s', '320x200', '-r', '35', '-i', '-', '-vf', filter, '-c:v', 'libx264', '-preset', 'slow', ...
        '-tune', 'animation', '-crf', num2str(opts.Crf), '-pix_fmt', 'yuv420p', silent}, ...
        fullfile(work, 'encode.log'));
    programs.add(encoder);
    pipe = encoder.getOutputStream();
else
    rows = floor((0:height - 1) * 200 / height) + 1;
    cols = floor((0:width - 1) * 320 / width) + 1;
    v = VideoWriter(silent, 'MPEG-4');
    v.FrameRate = 35;
    v.Quality = 95;
    open(v);
    closeVideo = onCleanup(@() close(v));
end

d = G_NewState();
d.iwadpath = wad;
d.myargv = {'doom', '-timedemo', 'VIDDEMO'};
d.myargc = numel(d.myargv);
d.fakeclock = true;
d.snd_capture = true;
frames = 0;
firstCounter = 0;
sfx = cell(4096, 1);
label = [];
started = tic;
d.i_capture = @capture;

back = cd(work);
goBack = onCleanup(@() cd(back));
evalc('D_DoomMain(d);');
clear goBack
if opts.ScreenBlocks > 0
    d.screenblocks = opts.ScreenBlocks;
    d.detailLevel = 0;
    R_SetViewSize(d, opts.ScreenBlocks, 0);
end
if opts.Label
    label = labelPixels(d, sprintf('MATLAB R%s', upper(version('-release'))));
end
while ~d.quitting
    D_RunFrame(d);
end
if isempty(ffmpeg)
    clear closeVideo
else
    pipe.close();
    encoder.waitFor();
    assert(encoder.exitValue() == 0, 'demovideo:ffmpeg', 'ffmpeg failed: %s', ...
        fileread(fullfile(work, 'encode.log')));
end
fprintf('%d frames (%.1f s of video) in %.0f s\n', frames, frames / 35, toc(started));

% Sound at 44100 a second: each of the mixer's 11025 samples held for 4.
effects = double(cell2mat(sfx(1:frames)));
effects = repelem(effects, 4, 1);
music = renderMusic(d.mus_log, firstCounter, frames);
wave = int16(effects + music * 32767);         % int16 clamps, as C's mixer does
wav = fullfile(work, 'sound.wav');
audiowrite(wav, wave, 44100);

if ~isempty(ffmpeg)
    cmd = sprintf(['"%s" -y -loglevel error -i "%s" -i "%s" -c:v copy -c:a aac -b:a 160k ' ...
        '-shortest -movflags +faststart "%s"'], ffmpeg, silent, wav, out);
    [status, msg] = system(cmd);
    assert(status == 0, 'demovideo:ffmpeg', 'ffmpeg failed: %s', msg);
    info = dir(out);
    fprintf('Video with sound, %.1f MB: %s\n', info.bytes / 1e6, out);
else
    copyfile(silent, out);
    copyfile(wav, fullfile(outFolder, [outBase '.wav']));
    fprintf('No ffmpeg on the PATH, so the video is silent: %s\nSound: %s\n', out, ...
        fullfile(outFolder, [outBase '.wav']));
end
if nargout == 0, clear out; end

    function capture(d)
        if isempty(d.i_palette), return; end      % before the first palette
        pal = uint8(round(d.i_palette * 255));
        idx = d.scr0;
        if ~isempty(label), idx(label(:, 1)) = label(:, 2); end
        if isempty(ffmpeg)
            big = double(idx(rows, cols)) + 1;
            writeVideo(v, reshape(pal(big, :), height, width, 3));
        else
            t = double(idx') + 1;                  % rows of pixels, left to right
            rgb = pal(t(:), :)';
            pipe.write(typecast(rgb(:), 'int8'));
        end
        frames = frames + 1;
        if frames == 1, firstCounter = d.frameCounter; end
        if frames > numel(sfx), sfx{2 * end} = []; end
        [L, R] = I_MixSound(d, 315);            % 11025 / 35 samples for this frame
        sfx{frames} = int16([L R]);
        if mod(frames, 700) == 0
            fprintf('  %d frames, %.0f s\n', frames, toc(started));
        end
    end
end

function cleanUp(work, programs)
% After an error ffmpeg may still be running and holding its log file open.
for k = 0:programs.size() - 1
    programs.get(k).destroy();
    programs.get(k).waitFor();
end
rmdir(work, 's');
end

function label = labelPixels(d, text)
% Screen indices and colours of text in the HUD font, right-aligned at the top of the screen.
xs = []; ys = []; vs = uint8([]);
x = 0;
for c = upper(text)
    k = double(c) - 33;                         % HU_FONTSTART is '!'
    if k < 0 || k >= numel(d.hu_font)
        x = x + 4;                              % a space, as HUlib_drawTextLine
        continue;
    end
    P = W_CachePatch(d, d.hu_font(k + 1));
    xs = [xs; x + P.x]; %#ok<AGROW>
    ys = [ys; P.y]; %#ok<AGROW>
    vs = [vs; P.v]; %#ok<AGROW>
    x = x + P.width;
end
left = 320 - 4 - x;
label = [sub2ind([200 320], ys + 3, xs + left + 1), double(vs)];
end

function p = startProcess(args, logFile)
% Starts a program with its input as a pipe and its messages in a file.
list = java.util.ArrayList();
for k = 1:numel(args)
    list.add(java.lang.String(args{k}));
end
builder = java.lang.ProcessBuilder(list);
builder.redirectOutput(java.io.File(logFile));
builder.redirectError(java.io.File(logFile));
p = builder.start();
end

function music = renderMusic(log, firstCounter, frames)
% Plays the logged music calls with Java's software synthesizer, as fast as it can.
% A call made after frameCounter reached f is heard from the next frame, f + 1.
total = frames / 35;
music = zeros(frames * 1260, 2);
if isempty(log) || ~usejava('jvm'), return; end
when = (cell2mat(log(:, 1)) + 1 - firstCounter) / 35;
when = max(0, when);

% The parts of songs heard: song, start, end, and the song time at the start.
parts = cell(0, 5);
song = []; looping = false; playing = false; offset = 0; from = 0;
volumes = zeros(0, 2);
for k = 1:size(log, 1)
    t = when(k);
    switch log{k, 2}
        case 'play'
            if playing, parts(end + 1, :) = {song, looping, from, t, offset}; end %#ok<AGROW>
            song = log{k, 3}{1}; looping = log{k, 3}{2};
            offset = 0; from = t; playing = true;
        case {'stop', 'pause'}
            % Java's sequencer keeps its place when stopped: resume goes on from there.
            if playing
                parts(end + 1, :) = {song, looping, from, t, offset}; %#ok<AGROW>
                offset = offset + t - from;
                playing = false;
            end
        case 'resume'
            if ~playing && ~isempty(song), from = t; playing = true; end
        case 'volume'
            volumes(end + 1, :) = [t, log{k, 3}]; %#ok<AGROW>
    end
end
if playing, parts(end + 1, :) = {song, looping, from, total, offset}; end
if isempty(parts), return; end

synth = javax.sound.midi.MidiSystem.getSynthesizer();
fmt = javax.sound.sampled.AudioFormat(single(44100), int32(16), int32(2), true, false);
stream = synth.openStream(fmt, []);
closeSynth = onCleanup(@() synth.close());
recv = synth.getReceiver();
for k = 1:size(volumes, 1)
    % The same master volume message as I_SetMusicVolume.
    level = round(min(volumes(k, 2), 15) / 15 * 16383);
    sysex = int8([-16 127 127 4 1 mod(level, 128) floor(level / 128) -9]);
    msg = javax.sound.midi.SysexMessage();
    msg.setMessage(sysex, int32(numel(sysex)));
    recv.send(msg, int64(round(volumes(k, 1) * 1e6)));
end
for k = 1:size(parts, 1)
    [msgs, times, len] = songEvents(parts{k, 1});
    [looping, from, to, offset] = parts{k, 2:5};
    if to <= from, continue; end
    loops = 0;
    if looping && len > 0, loops = floor((offset + to - from) / len); end
    for n = 0:loops
        t = times + n * len;
        keep = find(t >= offset & t < offset + to - from);
        for i = keep'
            recv.send(msgs{i}, int64(round((from + t(i) - offset) * 1e6)));
        end
    end
    % When the part ends, silence it, as stopping the sequencer does.
    for ch = 0:15
        off = javax.sound.midi.ShortMessage();
        off.setMessage(int32(176), int32(ch), int32(123), int32(0));
        recv.send(off, int64(round(to * 1e6)));
    end
end
limited = javax.sound.sampled.AudioInputStream(stream, fmt, int64(frames * 1260));
file = [tempname '.wav'];
removeFile = onCleanup(@() delete(file));
javax.sound.sampled.AudioSystem.write(limited, ...
    javaObject('javax.sound.sampled.AudioFileFormat$Type', 'WAVE', 'wav'), java.io.File(file));
y = audioread(file);
n = min(size(y, 1), size(music, 1));
music(1:n, :) = y(1:n, :);
end

function [msgs, times, len] = songEvents(midi)
% The MIDI song's messages, other than meta events, and their times in seconds.
seq = javax.sound.midi.MidiSystem.getSequence(java.io.ByteArrayInputStream(typecast(midi(:), 'int8')));
assert(seq.getDivisionType() == javax.sound.midi.Sequence.PPQ, 'demovideo:midi', 'Only PPQ MIDI is handled.');
ppq = double(seq.getResolution());
tracks = seq.getTracks();
msgs = {}; ticks = []; tempos = zeros(0, 2);
for t = 1:numel(tracks)
    track = tracks(t);
    for i = 0:track.size() - 1
        ev = track.get(i);
        m = ev.getMessage();
        if m.getStatus() == 255
            b = double(typecast(m.getMessage(), 'uint8'));
            if numel(b) >= 6 && b(2) == 81     % tempo: microseconds a quarter note
                tempos(end + 1, :) = [double(ev.getTick()), b(4) * 65536 + b(5) * 256 + b(6)]; %#ok<AGROW>
            end
            continue;
        end
        msgs{end + 1, 1} = m; %#ok<AGROW>
        ticks(end + 1, 1) = double(ev.getTick()); %#ok<AGROW>
    end
end
tempos = sortrows([0 500000; tempos]);
[~, keepLast] = unique(tempos(:, 1), 'last');
tempos = tempos(keepLast, :);
% Seconds at each tempo change, then at each event.
at = zeros(size(tempos, 1), 1);
for k = 2:size(tempos, 1)
    at(k) = at(k - 1) + (tempos(k, 1) - tempos(k - 1, 1)) * tempos(k - 1, 2) / ppq / 1e6;
end
toSeconds = @(tk) at(discretize(tk, [tempos(:, 1); inf])) + ...
    (tk - tempos(discretize(tk, [tempos(:, 1); inf]), 1)) .* tempos(discretize(tk, [tempos(:, 1); inf]), 2) / ppq / 1e6;
[ticks, order] = sort(ticks);
msgs = msgs(order);
times = toSeconds(ticks);
len = double(seq.getMicrosecondLength()) / 1e6;
end

function path = findFfmpeg()
[status, where] = system('where ffmpeg');
path = '';
if status == 0
    lines = strtrim(strsplit(strtrim(where), newline));
    path = lines{1};
    return;
end
% A MATLAB started before ffmpeg was installed has the old PATH: look in the saved one too.
if ~ispc, return; end
try
    saved = winqueryreg('HKEY_CURRENT_USER', 'Environment', 'Path');
catch
    return;
end
for folder = strsplit(saved, ';')
    candidate = fullfile(strtrim(folder{1}), 'ffmpeg.exe');
    if ~isempty(strtrim(folder{1})) && isfile(candidate)
        path = candidate;
        return;
    end
end
end
