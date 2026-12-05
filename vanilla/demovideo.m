function out = demovideo(demo, out, wad, height, quality)
%DEMOVIDEO  Turn a demo into an MP4 video, one frame per game tic (35 frames a second).
%   demovideo('..\saves\run.lmp')          a demo you recorded, writes run.mp4 beside it
%   demovideo('DEMO1')                     a demo inside the WAD, writes DEMO1.mp4 here
%   demovideo(demo, 'C:\path\video.mp4', 'C:\path\DOOM.WAD', 960)
%   demovideo(demo, [], [], 480, 25)       a small file, about 0.13 MB a second of video
%   The default, height 720 and quality 50, makes about 0.5 MB a second.
%   The demo is played by the game itself, with no window and no clock, so no frame is lost
%   however slow the computer. Use the WAD the demo was recorded with.
%   Sound: the game's own mixer makes the effects, 315 samples a frame, and Java's software synth
%   plays the music from the game's music calls. If ffmpeg is on the PATH the sound goes into the
%   MP4; otherwise the MP4 is silent and the sound is written beside it as a WAV file.
%
%   Recording a demo:  doom('-warp', '1', '1', '-record', 'run')
%   Play, and press q to stop recording. The game then closes and writes saves\run.lmp.
%   Do not name a demo after a map (e1m1): the game would find the demo instead of the map.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(here);
vd_path();

demo = char(demo);
if nargin < 3 || isempty(wad)
    wad = fullfile(here, '..', '..', 'matlab-doom-ref', 'wad', 'doom1.wad');
    if ~isfile(wad), wad = fullfile(here, '..', 'wad', 'freedoom1.wad'); end
end
wad = char(wad);
assert(isfile(wad), 'demovideo:wad', 'WAD not found: %s', wad);
if nargin < 4 || isempty(height), height = 720; end
if nargin < 5 || isempty(quality), quality = 50; end

% The game reads the demo from a .lmp file whose name is also its lump name.
work = tempname;
mkdir(work);
removeWork = onCleanup(@() rmdir(work, 's'));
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
if nargin < 2 || isempty(out), out = defaultOut; end
out = char(out);

% Doom's pixels are taller than wide: 320x200 fills a 4:3 screen.
height = 2 * round(height / 2);
width = 2 * round(height * 4 / 3 / 2);
rows = floor((0:height - 1) * 200 / height) + 1;
cols = floor((0:width - 1) * 320 / width) + 1;

[outFolder, outBase] = fileparts(out);
silent = fullfile(work, 'video.mp4');
v = VideoWriter(silent, 'MPEG-4');
v.FrameRate = 35;
v.Quality = quality;
open(v);
closeVideo = onCleanup(@() close(v));

d = G_NewState();
d.iwadpath = wad;
d.myargv = {'doom', '-timedemo', 'VIDDEMO'};
d.myargc = numel(d.myargv);
d.fakeclock = true;
d.snd_capture = true;
frames = 0;
firstCounter = 0;
sfx = cell(4096, 1);
started = tic;
d.i_capture = @capture;

back = cd(work);
goBack = onCleanup(@() cd(back));
evalc('D_DoomMain(d);');
clear goBack
while ~d.quitting
    D_RunFrame(d);
end
clear closeVideo
fprintf('%d frames (%.1f s of video) in %.0f s\n', frames, frames / 35, toc(started));

% Sound at 44100 a second: each of the mixer's 11025 samples held for 4.
effects = double(cell2mat(sfx(1:frames)));
effects = repelem(effects, 4, 1);
music = renderMusic(d.mus_log, firstCounter, frames);
wave = int16(effects + music * 32767);         % int16 clamps, as C's mixer does
wav = fullfile(work, 'sound.wav');
audiowrite(wav, wave, 44100);

ffmpeg = findFfmpeg();
if ~isempty(ffmpeg)
    cmd = sprintf('"%s" -y -loglevel error -i "%s" -i "%s" -c:v copy -c:a aac -b:a 128k -shortest "%s"', ...
        ffmpeg, silent, wav, out);
    [status, msg] = system(cmd);
    assert(status == 0, 'demovideo:ffmpeg', 'ffmpeg failed: %s', msg);
    fprintf('Video with sound: %s\n', out);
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
        idx = double(d.scr0(rows, cols)) + 1;
        writeVideo(v, reshape(pal(idx, :), height, width, 3));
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
