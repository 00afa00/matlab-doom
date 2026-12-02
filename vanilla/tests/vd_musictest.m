function vd_musictest()
%VD_MUSICTEST  Every music lump of both WADs is accepted by Java, with a sensible length.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
vd_path();
wads = {fullfile(fileparts(fileparts(root)), 'matlab-doom-ref', 'wad', 'doom1.wad'), ...
    fullfile(fileparts(root), 'wad', 'freedoom1.wad')};
for w = 1:numel(wads)
    [lumps, names] = musicLumps(wads{w});
    seconds = zeros(1, numel(lumps));
    converted = 0;
    tConvert = 0;
    for k = 1:numel(lumps)
        data = lumps{k};
        if strcmp(char(data(1:3)'), 'MUS')
            t = tic;
            data = mus2mid(data);
            tConvert = tConvert + toc(t);
            converted = converted + 1;
        end
        assert(strcmp(char(data(1:4)'), 'MThd'), 'vd_musictest:format', '%s is neither MUS nor MIDI.', names{k});
        stream = java.io.ByteArrayInputStream(typecast(data(:), 'int8'));
        seq = javax.sound.midi.MidiSystem.getSequence(stream);
        seconds(k) = double(seq.getMicrosecondLength()) / 1e6;
        assert(seconds(k) > 1 && seconds(k) < 1200, 'vd_musictest:length', '%s lasts %.1f s.', names{k}, seconds(k));
    end
    fprintf('%s: %d lumps, %d converted in %.0f ms each, %.0f to %.0f s long\n', wads{w}, numel(lumps), ...
        converted, 1000 * tConvert / max(converted, 1), min(seconds), max(seconds));
    for k = 1:min(3, numel(lumps))
        fprintf('  %s %.1f s\n', names{k}, seconds(k));
    end
end
timingAndMapping();
disp('musictest OK');
end

function timingAndMapping()
% A small hand-made MUS score, and the exact bytes it must give.
body = [ ...
    uint8(hex2dec('41')), 0, 30, ...                % channel 1: instrument 30, no delay
    uint8(hex2dec('11')), 128 + 60, 100, ...        % channel 1: note 60 at volume 100
    uint8(hex2dec('9F')), 128 + 35, 90, 129, 5, ... % channel 15: note 35 at 90, delay 133
    uint8(hex2dec('20')), 200, ...                  % channel 0: pitch wheel 200
    uint8(hex2dec('11')), 61, ...                   % channel 1: note 61, volume unchanged
    uint8(hex2dec('41')), 3, 200, ...               % channel 1: volume, 200 clipped to 127
    uint8(hex2dec('31')), 11, ...                   % channel 1: all notes off
    uint8(hex2dec('81')), 60, 10, ...               % channel 1: note 60 off, delay 10
    uint8(hex2dec('60'))];
start = 16;
mus = [uint8('MUS') 26, uint8(mod(numel(body), 256)), 0, start, 0, 1, 0, 0, 0, 0, 0, 0, 0, body]';
mid = mus2mid(mus);
want = [ ...
    0 255 81 3 7 161 32, ...
    0 176 123 0, ...            % first use of MUS 1: all notes off, MIDI channel 0
    0 192 30, ...
    0 144 60 100, ...
    0 153 35 90, ...            % percussion on channel 9
    129 5 177 123 0, ...        % delay 133 written; MUS channel 0 gets MIDI channel 1
    0 225 0 100, ...            % 200 * 64 = 12800 = lsb 0, msb 100
    0 144 61 100, ...
    0 176 7 127, ...
    0 176 123 0, ...
    0 128 60 0, ...
    10 255 47 0];
got = double(mid(23:end))';
assert(isequal(got, want), 'vd_musictest:bytes', 'Converted bytes differ: %s', mat2str(got));
assert(isequal(double(mid(13:14))', [0 70]), 'vd_musictest:division', 'Not 70 ticks a quarter.');
assert(isequal(double(mid(19:22))', [0 0 0 numel(want)]), 'vd_musictest:length', 'Wrong track length.');
stream = java.io.ByteArrayInputStream(typecast(mid(:), 'int8'));
seq = javax.sound.midi.MidiSystem.getSequence(stream);
assert(abs(double(seq.getMicrosecondLength()) / 1e6 - 143 / 140) < 0.001, 'vd_musictest:timing', ...
    'Length is %g s, not 143 ticks at 140 Hz.', double(seq.getMicrosecondLength()) / 1e6);
end

function [lumps, names] = musicLumps(wadPath)
fid = fopen(wadPath, 'rb');
assert(fid > 0, 'vd_musictest:wad', 'Cannot open %s', wadPath);
b = fread(fid, inf, '*uint8');
fclose(fid);
n = double(typecast(b(5:8), 'int32'));
dir0 = double(typecast(b(9:12), 'int32'));
lumps = {};
names = {};
for k = 0:n - 1
    e = b(dir0 + 16 * k + 1:dir0 + 16 * k + 16);
    name = char(e(9:16)');
    name = name(name ~= 0);
    if startsWith(name, 'D_')
        pos = double(typecast(e(1:4), 'int32'));
        size = double(typecast(e(5:8), 'int32'));
        if size >= 4
            lumps{end + 1} = b(pos + 1:pos + size); %#ok<AGROW>
            names{end + 1} = name; %#ok<AGROW>
        end
    end
end
end
