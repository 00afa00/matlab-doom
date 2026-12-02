function r = P_ChangeSector(d, sector, crunch)
%P_CHANGESECTOR  After a sector's floor or ceiling height changes, adjusts all things touching it.
%   If anything doesn't fit anymore, true will be returned. If crunch is true, they will
%   take damage as they are being crushed. If crunch is false, you should set the sector
%   height back the way it was and call P_ChangeSector again to undo the changes.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.nofit = false;
d.crushchange = crunch;

% re-check heights for all things near the moving sector.
% blockbox is [top bottom left right].
for x = d.sec_blockbox(sector, 3):d.sec_blockbox(sector, 4)
    for y = d.sec_blockbox(sector, 2):d.sec_blockbox(sector, 1)
        P_BlockThingsIterator(d, x, y, @PIT_ChangeSector);
    end
end

r = d.nofit;
end

function r = PIT_ChangeSector(d, thing)
%PIT_CHANGESECTOR  Clips a thing to the new heights, and crushes it if it doesn't fit.
E = d.E;
if P_ThingHeightClip(d, thing)
    % keep checking
    r = true;
    return;
end

% crunch bodies to giblets
if d.mo_health(thing) <= 0
    P_SetMobjState(d, thing, E.S_GIBS);

    d.mo_flags(thing) = d.mo_flags(thing) - bitand(d.mo_flags(thing), E.MF_SOLID);
    d.mo_height(thing) = 0;
    d.mo_radius(thing) = 0;

    % keep checking
    r = true;
    return;
end

% crunch dropped items
if bitand(d.mo_flags(thing), E.MF_DROPPED) ~= 0
    P_RemoveMobj(d, thing);

    % keep checking
    r = true;
    return;
end

if bitand(d.mo_flags(thing), E.MF_SHOOTABLE) == 0
    % assume it is bloody gibs or something
    r = true;
    return;
end

d.nofit = true;

if d.crushchange && mod(d.leveltime, 4) == 0
    P_DamageMobj(d, thing, 0, 0, 10);

    % spray blood in a random direction
    mo = P_SpawnMobj(d, d.mo_x(thing), d.mo_y(thing), ...
        wrap32(d.mo_z(thing) + fix(d.mo_height(thing) / 2)), E.MT_BLOOD);

    r1 = P_Random(d);
    r2 = P_Random(d);
    d.mo_momx(mo) = (r1 - r2) * 4096;
    r1 = P_Random(d);
    r2 = P_Random(d);
    d.mo_momy(mo) = (r1 - r2) * 4096;
end

% keep checking (crush other things)
r = true;
end

function r = P_ThingHeightClip(d, thing)
%P_THINGHEIGHTCLIP  Adjusts a valid thing's floorz, ceilingz, and possibly z.
%   Called for all nearby monsters whenever a sector changes height. If the thing
%   doesn't fit, the z will be set to the lowest value and false will be returned.
onfloor = d.mo_z(thing) == d.mo_floorz(thing);

P_CheckPosition(d, thing, d.mo_x(thing), d.mo_y(thing));
% what about stranding a monster partially off an edge?

d.mo_floorz(thing) = d.tmfloorz;
d.mo_ceilingz(thing) = d.tmceilingz;

if onfloor
    % walking monsters rise and fall with the floor
    d.mo_z(thing) = d.mo_floorz(thing);
else
    % don't adjust a floating monster unless forced to
    if wrap32(d.mo_z(thing) + d.mo_height(thing)) > d.mo_ceilingz(thing)
        d.mo_z(thing) = wrap32(d.mo_ceilingz(thing) - d.mo_height(thing));
    end
end

if wrap32(d.mo_ceilingz(thing) - d.mo_floorz(thing)) < d.mo_height(thing)
    r = false;
    return;
end
r = true;
end
