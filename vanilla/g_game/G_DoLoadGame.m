function G_DoLoadGame(d)
%G_DOLOADGAME  Load a saved game. The file: 24 bytes of description, 16 of version, then doubles.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
d.gameaction = E.ga_nothing;

bytes = M_ReadFile(d, d.savename);

% skip the description field
raw = bytes(25:40)';
z = find(raw == 0, 1);
if ~isempty(z), raw = raw(1:z - 1); end
if ~strcmp(char(raw), sprintf('version %d', E.VERSION))
    return;                                 % bad version
end
d.save_buf = typecast(bytes(41:end), 'double')';
d.save_p = 0;

h = saveg_get(d, 7);
d.gameskill = h(1);
d.gameepisode = h(2);
d.gamemap = h(3);
d.playeringame = h(4:7)' ~= 0;

% load a base level
G_InitNew(d, d.gameskill, d.gameepisode, d.gamemap);

% get the times
t = saveg_get(d, 3);
d.leveltime = t(1) * 65536 + t(2) * 256 + t(3);

% dearchive all the modifications
P_UnArchivePlayers(d);
P_UnArchiveWorld(d);
P_UnArchiveThinkers(d);
P_UnArchiveSpecials(d);

if saveg_get(d, 1) ~= 29                    % 0x1d
    error('doom:G_DoLoadGame', 'Bad savegame');
end

% done
d.save_buf = [];

if d.setsizeneeded
    R_ExecuteSetViewSize(d);
end

% draw the pattern into the back screen
R_FillBackScreen(d);
end
