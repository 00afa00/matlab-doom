function P_SpawnStrobeFlash(d, sector, fastOrSlow, inSync)
%P_SPAWNSTROBEFLASH  Start a strobe light in a sector.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

id = d.newThinker();

P_AddThinker(d, id, d.E.TH_STROBE);

maxlight = d.sec_lightlevel(sector);
minlight = P_FindMinSurroundingLight(d, sector, d.sec_lightlevel(sector));

if minlight == maxlight
    minlight = 0;
end

% nothing special about it during gameplay
d.sec_special(sector) = 0;

if ~inSync
    count = bitand(P_Random(d), 7) + 1;
else
    count = 1;
end
d.th_data{id} = struct('sector', sector, 'count', count, 'minlight', minlight, ...
    'maxlight', maxlight, 'darktime', fastOrSlow, 'brighttime', d.E.STROBEBRIGHT);
end
