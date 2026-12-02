function P_RadiusAttack(d, spot, source, damage)
%P_RADIUSATTACK  Source is the creature that caused the explosion at spot.
% (damage + MAXRADIUS) << FRACBITS, with MAXRADIUS being 32*FRACUNIT, so the MAXRADIUS
% part overflows to nothing in C. wrap32 keeps that: dist is only damage << FRACBITS.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

dist = wrap32((damage + 2097152) * 65536);
yh = floor(wrap32(d.mo_y(spot) + dist - d.bmaporgy) / 8388608);
yl = floor(wrap32(d.mo_y(spot) - dist - d.bmaporgy) / 8388608);
xh = floor(wrap32(d.mo_x(spot) + dist - d.bmaporgx) / 8388608);
xl = floor(wrap32(d.mo_x(spot) - dist - d.bmaporgx) / 8388608);
d.bombspot = spot;
d.bombsource = source;
d.bombdamage = damage;

for y = yl:yh
    for x = xl:xh
        P_BlockThingsIterator(d, x, y, @PIT_RadiusAttack);
    end
end
end

function r = PIT_RadiusAttack(d, thing)
%PIT_RADIUSATTACK  bombsource is the creature that caused the explosion at bombspot.
E = d.E;
if bitand(d.mo_flags(thing), E.MF_SHOOTABLE) == 0
    r = true;
    return;
end

% Boss spider and cyborg take no damage from concussion.
if d.mo_type(thing) == E.MT_CYBORG || d.mo_type(thing) == E.MT_SPIDER
    r = true;
    return;
end

dx = wrap32(abs(wrap32(d.mo_x(thing) - d.mo_x(d.bombspot))));
dy = wrap32(abs(wrap32(d.mo_y(thing) - d.mo_y(d.bombspot))));

if dx > dy
    dist = dx;
else
    dist = dy;
end
dist = floor(wrap32(dist - d.mo_radius(thing)) / 65536);

if dist < 0
    dist = 0;
end

if dist >= d.bombdamage
    r = true;   % out of range
    return;
end

if P_CheckSight(d, thing, d.bombspot)
    % must be in direct path
    P_DamageMobj(d, thing, d.bombspot, d.bombsource, d.bombdamage - dist);
end

r = true;
end
