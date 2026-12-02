function A = wd_sound(cmd, A, varargin)
%WD_SOUND  Sound effects and music from the WAD, played through MATLAB's Java.
%   A = wd_sound('init', [], wadPath)      opens the sound effects
%   A = wd_sound('music', A, mapName)      starts the map's music, looping
%   A = wd_sound('play', A, W.sfx, p)      plays what the game asked for this frame
%   A = wd_sound('toggleMusic', A)         turns the music off or on
%   wd_sound('close', A)                   stops everything
%   A = wd_sound('none', [])               a silent state where nothing plays
%
%   Java plays in its own thread, so starting a sound does not hold up the game.
%   Where Java audio is missing, as on a machine with no sound device, A.on is false
%   and every command does nothing.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

switch cmd
    case 'none'
        A = silent();
    case 'init'
        A = openAudio(varargin{1});
    case 'music'
        if A.on, A = startMusic(A, varargin{1}); end
    case 'play'
        if A.on, playQueue(A, varargin{1}, varargin{2}); end
    case 'toggleMusic'
        if A.on, A = toggleMusic(A); end
    case 'close'
        closeAudio(A);
    otherwise
        error('wd_sound:cmd', 'Unknown command %s.', cmd);
end
end

%% ======================= opening =======================
function A = silent()
A = struct('on', false, 'clips', [], 'gains', [], 'wad', [], 'sequencer', [], 'musicOn', true, 'music', '');
end

function A = openAudio(wadPath)
A = silent();
if ~usejava('jvm'), return; end
try
    A.wad = wd_soundlumps(wadPath);
    A.clips = containers.Map('KeyType', 'char', 'ValueType', 'any');
    A.gains = containers.Map('KeyType', 'char', 'ValueType', 'any');
    names = keys(A.wad.effects);
    for i = 1:numel(names)
        s = A.wad.effects(names{i});
        fmt = javax.sound.sampled.AudioFormat(single(s.rate), int32(8), int32(1), false, false);
        clip = javax.sound.sampled.AudioSystem.getClip();
        clip.open(fmt, typecast(s.samples, 'int8'), int32(0), int32(numel(s.samples)));
        A.clips(names{i}) = clip;
        A.gains(names{i}) = clip.getControls();
    end
    A.on = true;
catch err
    A.on = false;
    closeAudio(A);
    fprintf('No sound: %s\n', firstLine(err.message));
    return;
end
try
    A.sequencer = javax.sound.midi.MidiSystem.getSequencer();
    A.sequencer.open();
catch err
    A.sequencer = [];
    fprintf('No music: %s\n', firstLine(err.message));
end
end

function closeAudio(A)
if isempty(A.clips), return; end
names = keys(A.clips);
for i = 1:numel(names)
    clip = A.clips(names{i});
    try
        clip.stop();
        clip.close();
    catch
    end
end
stopMusic(A);
end

function t = firstLine(s)
t = strtok(s, newline);
end

%% ======================= effects =======================
function playQueue(A, queue, p)
% Doom's rule: full volume within 200 units, silent at 1200. Only the loudest of the
% same sound in one frame is played, since the same clip would restart anyway.
if isempty(queue), return; end
names = queue(:, 1);
[unique_, ~, which] = unique(names);
for i = 1:numel(unique_)
    best = 0;
    for k = find(which == i)'
        best = max(best, loudness(queue{k, 2}, queue{k, 3}, p));
    end
    if best > 0 && isKey(A.clips, unique_{i})
        startClip(A, unique_{i}, best);
    end
end
end

function v = loudness(x, y, p)
if isempty(x)       % the player's own sounds
    v = 1;
else
    v = max(0, min(1, (1200 - hypot(x - p.x, y - p.y)) / 1000));
end
end

function startClip(A, name, volume)
clip = A.clips(name);
controls = A.gains(name);
try
    controls(1).setValue(single(max(-40, 20 * log10(volume))));   % master gain, in dB
    clip.stop();
    clip.setFramePosition(int32(0));
    clip.start();
catch
    % A sound that fails to start is not worth stopping the game for.
end
end

%% ======================= music =======================
function A = startMusic(A, mapName)
A.music = mapName;
if ~A.musicOn, return; end
lump = ['D_' mapName];
if isempty(A.sequencer), return; end
A.sequencer.stop();
if ~isKey(A.wad.music, lump), return; end
try
    bytes = typecast(A.wad.music(lump), 'int8');
    A.sequencer.setSequence(javax.sound.midi.MidiSystem.getSequence(java.io.ByteArrayInputStream(bytes)));
    A.sequencer.setLoopCount(int32(-1));       % -1 is LOOP_CONTINUOUSLY
    A.sequencer.start();
catch err
    fprintf('No music: %s\n', firstLine(err.message));
end
end

function stopMusic(A)
if isempty(A.sequencer), return; end
try
    A.sequencer.stop();
    A.sequencer.close();
catch
end
end

function A = toggleMusic(A)
A.musicOn = ~A.musicOn;
if A.musicOn
    A = startMusic(A, A.music);
elseif ~isempty(A.sequencer)
    A.sequencer.stop();
end
end
