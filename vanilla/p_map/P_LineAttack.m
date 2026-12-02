function P_LineAttack(d, t1, angle, distance, slope, damage)
%P_LINEATTACK  Fires along an angle and slope. If damage is 0, it is just a test trace.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
angle = floor(angle / 524288);
d.shootthing = t1;
d.la_damage = damage;
x2 = wrap32(d.mo_x(t1) + floor(distance / 65536) * d.finecosine(angle + 1));
y2 = wrap32(d.mo_y(t1) + floor(distance / 65536) * d.finesine(angle + 1));
d.shootz = wrap32(d.mo_z(t1) + floor(d.mo_height(t1) / 2) + 524288);
d.attackrange = distance;
d.aimslope = slope;

P_PathTraverse(d, d.mo_x(t1), d.mo_y(t1), x2, y2, ...
    bitor(E.PT_ADDLINES, E.PT_ADDTHINGS), @PTR_ShootTraverse);
end

function r = PTR_ShootTraverse(d, k)
%PTR_SHOOTTRAVERSE  Hits the first line or thing the shot reaches.
E = d.E;
if d.ic_isaline(k)
    li = d.ic_d(k);

    if d.ln_special(li) ~= 0
        P_ShootSpecialLine(d, d.shootthing, li);
    end

    if bitand(d.ln_flags(li), E.ML_TWOSIDED) == 0
        r = hitline(d, k, li);
        return;
    end

    % crosses a two sided line
    P_LineOpening(d, li);

    dist = FixedMul(d.attackrange, d.ic_frac(k));

    front = d.ln_frontsector(li);
    back = d.ln_backsector(li);

    if d.sec_floorheight(front) ~= d.sec_floorheight(back)
        slope = FixedDiv(wrap32(d.openbottom - d.shootz), dist);
        if slope > d.aimslope
            r = hitline(d, k, li);
            return;
        end
    end

    if d.sec_ceilingheight(front) ~= d.sec_ceilingheight(back)
        slope = FixedDiv(wrap32(d.opentop - d.shootz), dist);
        if slope < d.aimslope
            r = hitline(d, k, li);
            return;
        end
    end

    % shot continues
    r = true;
    return;
end

% shoot a thing
th = d.ic_d(k);
if th == d.shootthing
    r = true;   % can't shoot self
    return;
end

if bitand(d.mo_flags(th), E.MF_SHOOTABLE) == 0
    r = true;   % corpse or something
    return;
end

% check angles to see if the thing can be aimed at
dist = FixedMul(d.attackrange, d.ic_frac(k));
thingtopslope = FixedDiv(wrap32(d.mo_z(th) + d.mo_height(th) - d.shootz), dist);

if thingtopslope < d.aimslope
    r = true;   % shot over the thing
    return;
end

thingbottomslope = FixedDiv(wrap32(d.mo_z(th) - d.shootz), dist);

if thingbottomslope > d.aimslope
    r = true;   % shot under the thing
    return;
end

% hit thing
% position a bit closer
frac = wrap32(d.ic_frac(k) - FixedDiv(655360, d.attackrange));

x = wrap32(d.trace_x + FixedMul(d.trace_dx, frac));
y = wrap32(d.trace_y + FixedMul(d.trace_dy, frac));
z = wrap32(d.shootz + FixedMul(d.aimslope, FixedMul(frac, d.attackrange)));

% Spawn bullet puffs or blood spots, depending on target type.
if bitand(d.mo_flags(d.ic_d(k)), E.MF_NOBLOOD) ~= 0
    P_SpawnPuff(d, x, y, z);
else
    P_SpawnBlood(d, x, y, z, d.la_damage);
end

if d.la_damage ~= 0
    P_DamageMobj(d, th, d.shootthing, d.shootthing, d.la_damage);
end

% don't go any farther
r = false;
end

function r = hitline(d, k, li)
%HITLINE  The hitline label of PTR_ShootTraverse.
% position a bit closer
frac = wrap32(d.ic_frac(k) - FixedDiv(262144, d.attackrange));
x = wrap32(d.trace_x + FixedMul(d.trace_dx, frac));
y = wrap32(d.trace_y + FixedMul(d.trace_dy, frac));
z = wrap32(d.shootz + FixedMul(d.aimslope, FixedMul(frac, d.attackrange)));

front = d.ln_frontsector(li);
back = d.ln_backsector(li);

if d.sec_ceilingpic(front) == d.skyflatnum
    % don't shoot the sky!
    if z > d.sec_ceilingheight(front)
        r = false;
        return;
    end

    % it's a sky hack wall
    if back > 0 && d.sec_ceilingpic(back) == d.skyflatnum
        r = false;
        return;
    end
end

% Spawn bullet puffs.
P_SpawnPuff(d, x, y, z);

% don't go any farther
r = false;
end
