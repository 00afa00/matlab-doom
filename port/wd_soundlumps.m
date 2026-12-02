function S = wd_soundlumps(wadPath)
%WD_SOUNDLUMPS  Read the sound effects and music out of a WAD.
%   S.effects maps a lump name such as 'DSPISTOL' to a struct with rate and samples
%   (unsigned 8 bit). S.music maps a lump name such as 'D_E1M1' to its raw bytes.
%   Music is only kept if it is standard MIDI. Doom's own MUS format is not read.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

fid = fopen(wadPath, 'rb');
assert(fid > 0, 'wd_soundlumps:open', 'Cannot open WAD: %s', wadPath);
b = fread(fid, inf, '*uint8');
fclose(fid);

nLumps = double(typecast(b(5:8), 'int32'));
dirOff = double(typecast(b(9:12), 'int32'));
D = reshape(b(dirOff + 1 : dirOff + 16 * nLumps), 16, nLumps);
pos = double(typecast(reshape(D(1:4, :), [], 1), 'int32'));
sz = double(typecast(reshape(D(5:8, :), [], 1), 'int32'));

S.effects = containers.Map('KeyType', 'char', 'ValueType', 'any');
S.music = containers.Map('KeyType', 'char', 'ValueType', 'any');
for i = 1:nLumps
    raw = char(D(9:16, i)');
    name = raw(raw ~= 0);
    if startsWith(name, 'DS') && sz(i) > 8
        lump = b(pos(i) + 1 : pos(i) + sz(i));
        if typecast(lump(1:2), 'uint16') ~= 3, continue; end    % 3 is digitised sound
        count = double(typecast(lump(5:8), 'uint32'));
        % The first and last 16 samples are padding, unless the header lies.
        if count <= 32 || 8 + count > numel(lump), continue; end
        S.effects(name) = struct('rate', double(typecast(lump(3:4), 'uint16')), ...
            'samples', lump(8 + 17 : 8 + count - 16));
    elseif startsWith(name, 'D_') && sz(i) > 4
        lump = b(pos(i) + 1 : pos(i) + sz(i));
        if strcmp(char(lump(1:4)'), 'MThd')
            S.music(name) = lump;
        end
    end
end
end
