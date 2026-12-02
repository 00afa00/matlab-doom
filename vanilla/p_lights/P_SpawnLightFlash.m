function P_SpawnLightFlash(d, sector)
%P_SPAWNLIGHTFLASH  Start broken light flashing in a sector, found when the map loads.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

% nothing special about it during gameplay
d.sec_special(sector) = 0;

id = d.newThinker();

P_AddThinker(d, id, d.E.TH_LIGHTFLASH);

maxlight = d.sec_lightlevel(sector);

minlight = P_FindMinSurroundingLight(d, sector, d.sec_lightlevel(sector));
maxtime = 64;
mintime = 7;
count = bitand(P_Random(d), maxtime) + 1;
d.th_data{id} = struct('sector', sector, 'count', count, 'maxlight', maxlight, ...
    'minlight', minlight, 'maxtime', maxtime, 'mintime', mintime);
end
