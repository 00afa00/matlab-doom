function varargout = wd_savegame(cmd, dirName, varargin)
%WD_SAVEGAME  Save slots. A save holds what has changed, not the graphics.
%   slots = wd_savegame('list', dir)                    six descriptions, '' if empty
%   wd_savegame('save', dir, slot, L, W, p, map, skill, wadPath)
%   [L0, L, W, p, map, skill] = wd_savegame('load', dir, slot, wadPath)
%
%   L0 is the level as it starts, for restarting after a death. A save only loads with
%   the WAD it was made with, because it refers to that WAD's pictures by number.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

switch cmd
    case 'list'
        varargout{1} = listSlots(dirName);
    case 'save'
        saveSlot(dirName, varargin{:});
    case 'load'
        [varargout{1:6}] = loadSlot(dirName, varargin{:});
    otherwise
        error('wd_savegame:cmd', 'Unknown command %s.', cmd);
end
end

function names = changingFields()
names = {'secFloor', 'secCeil', 'secLight', 'secFloorPic', 'secCeilPic', 'secSpecial', ...
    'lnSpecial', 'lnSeen', 'sgUpper', 'sgLower', 'sgMid', 'sgU0', 'things', 'missiles', ...
    'nextUid', 'lights', 'texFrame', 'flatFrame', 'animTic'};
end

function file = slotFile(dirName, slot)
file = fullfile(dirName, sprintf('slot%d.mat', slot));
end

function slots = listSlots(dirName)
slots = repmat({''}, 1, 6);
for k = 1:6
    file = slotFile(dirName, k);
    if ~isfile(file), continue; end
    try
        s = load(file, 'desc');
        slots{k} = s.desc;
    catch
        slots{k} = 'UNREADABLE SAVE';
    end
end
end

function saveSlot(dirName, slot, L, W, p, map, skill, wadPath)
if ~isfolder(dirName), mkdir(dirName); end
G.desc = sprintf('%s  %s', map, char(datetime('now', 'Format', 'dd.MM HH:mm')));
G.map = map;
G.skill = skill;
[~, G.wadName] = fileparts(wadPath);
for f = changingFields()
    G.level.(f{1}) = L.(f{1});
end
W.sfx = cell(0, 3);
G.world = W;
G.player = p;
save(slotFile(dirName, slot), '-struct', 'G');
end

function [L0, L, W, p, map, skill] = loadSlot(dirName, slot, wadPath)
G = load(slotFile(dirName, slot));
[~, wadName] = fileparts(wadPath);
assert(strcmp(G.wadName, wadName), 'wd_savegame:wad', ...
    'This save was made with %s.', G.wadName);
L0 = wd_loadwad(wadPath, G.map, {}, G.skill);
L = L0;
for f = changingFields()
    L.(f{1}) = G.level.(f{1});
end
L = wd_linegeom(L);
W = G.world;
p = G.player;
map = G.map;
skill = G.skill;
end
