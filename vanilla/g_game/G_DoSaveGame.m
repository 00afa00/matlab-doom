function G_DoSaveGame(d)
%G_DOSAVEGAME  Save the game. C builds the buffer inside screens[1]; R_FillBackScreen below
%   covers all of it that can ever be seen, so here it has its own buffer.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
name = G_SaveName(d, d.savegameslot);
d.save_buf = zeros(1, 65536);
d.save_p = 0;

h = zeros(1, 7);
h(1) = d.gameskill;
h(2) = d.gameepisode;
h(3) = d.gamemap;
h(4:7) = double(d.playeringame);
saveg_put(d, h);
lt = d.leveltime;
saveg_put(d, [mod(floor(lt / 65536), 256), mod(floor(lt / 256), 256), mod(lt, 256)]);

P_ArchivePlayers(d);
P_ArchiveWorld(d);
P_ArchiveThinkers(d);
P_ArchiveSpecials(d);

saveg_put(d, 29);                           % consistancy marker

desc = zeros(24, 1, 'uint8');
n = min(numel(d.savedescription), 24);
desc(1:n) = uint8(d.savedescription(1:n));
vers = zeros(16, 1, 'uint8');
v = sprintf('version %d', E.VERSION);
vers(1:numel(v)) = uint8(v);
body = typecast(d.save_buf(1:d.save_p), 'uint8');
M_WriteFile(d, name, [desc; vers; body(:)]);
d.save_buf = [];

d.gameaction = E.ga_nothing;
d.savedescription = '';

d.pl_message{d.consoleplayer} = 'game saved.';

% draw the pattern into the back screen
R_FillBackScreen(d);
end
