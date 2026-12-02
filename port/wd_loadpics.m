function S = wd_loadpics(wadPath)
%WD_LOADPICS  The pictures of the menus and level-end screens, and the maps in a WAD.
%   S.pics maps a lump name to a picture. S.maps lists the map names, in WAD order.
%   These are the same for every level, so this runs once, not for each map.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

fid = fopen(wadPath, 'rb');
assert(fid > 0, 'wd_loadpics:open', 'Cannot open WAD: %s', wadPath);
b = fread(fid, inf, '*uint8');
fclose(fid);

nLumps = double(typecast(b(5:8), 'int32'));
dirOff = double(typecast(b(9:12), 'int32'));
D = reshape(b(dirOff + 1 : dirOff + 16 * nLumps), 16, nLumps);
pos = double(typecast(reshape(D(1:4, :), [], 1), 'int32'));
sz = double(typecast(reshape(D(5:8, :), [], 1), 'int32'));

S.pics = containers.Map('KeyType', 'char', 'ValueType', 'any');
S.maps = {};
for i = 1:nLumps
    raw = char(D(9:16, i)');
    name = upper(raw(raw ~= 0));
    if ~isempty(regexp(name, '^(E\dM\d|MAP\d\d)$', 'once'))
        S.maps{end + 1} = name;
    elseif isScreenPicture(name) && sz(i) > 8
        try
            [img, mask, lo, to] = wd_decodepatch(b(pos(i) + 1 : pos(i) + sz(i)));
            S.pics(name) = struct('img', img, 'mask', mask, 'lo', lo, 'to', to);
        catch
            % A lump that only looks like a picture by its name is left out.
        end
    end
end
end

function tf = isScreenPicture(name)
% The WIA pictures are the animated map backgrounds, which are not drawn.
tf = any(strcmp(name, {'TITLEPIC', 'INTERPIC'})) ...
    || (startsWith(name, 'WI') && ~startsWith(name, 'WIA')) ...
    || startsWith(name, {'M_', 'CWILV', 'STCFN'});
end
