function P_SpawnFireFlicker(d, sector)
%P_SPAWNFIREFLICKER  Start a firelight flicker in a sector.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

% Note that we are resetting sector attributes.
% Nothing special about it during gameplay.
d.sec_special(sector) = 0;

id = d.newThinker();

P_AddThinker(d, id, d.E.TH_FIREFLICKER);

maxlight = d.sec_lightlevel(sector);
minlight = P_FindMinSurroundingLight(d, sector, d.sec_lightlevel(sector)) + 16;
d.th_data{id} = struct('sector', sector, 'count', 4, 'maxlight', maxlight, 'minlight', minlight);
end
