function P_SpawnGlowingLight(d, sector)
%P_SPAWNGLOWINGLIGHT  Start a glowing light in a sector.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

id = d.newThinker();

P_AddThinker(d, id, d.E.TH_GLOW);

minlight = P_FindMinSurroundingLight(d, sector, d.sec_lightlevel(sector));
maxlight = d.sec_lightlevel(sector);
d.th_data{id} = struct('sector', sector, 'minlight', minlight, 'maxlight', maxlight, 'direction', -1);

d.sec_special(sector) = 0;
end
