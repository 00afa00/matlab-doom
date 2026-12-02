function slope = P_AimLineAttack(d, t1, angle, distance)
%P_AIMLINEATTACK  Looks for a target along an angle. Returns the slope to it, or 0.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
angle = floor(angle / 524288);
d.shootthing = t1;

x2 = wrap32(d.mo_x(t1) + floor(distance / 65536) * d.finecosine(angle + 1));
y2 = wrap32(d.mo_y(t1) + floor(distance / 65536) * d.finesine(angle + 1));
d.shootz = wrap32(d.mo_z(t1) + floor(d.mo_height(t1) / 2) + 524288);

% can't shoot outside view angles: 100*FRACUNIT/160
d.topslope = 40960;
d.bottomslope = -40960;

d.attackrange = distance;
d.linetarget = 0;

P_PathTraverse(d, d.mo_x(t1), d.mo_y(t1), x2, y2, ...
    bitor(E.PT_ADDLINES, E.PT_ADDTHINGS), @PTR_AimTraverse);

if d.linetarget > 0
    slope = d.aimslope;
    return;
end
slope = 0;
end

function r = PTR_AimTraverse(d, k)
%PTR_AIMTRAVERSE  Sets linetarget and aimslope when a target is aimed at.
E = d.E;
if d.ic_isaline(k)
    li = d.ic_d(k);

    if bitand(d.ln_flags(li), E.ML_TWOSIDED) == 0
        r = false;  % stop
        return;
    end

    % Crosses a two sided line.
    % A two sided line will restrict the possible target ranges.
    P_LineOpening(d, li);

    if d.openbottom >= d.opentop
        r = false;  % stop
        return;
    end

    dist = FixedMul(d.attackrange, d.ic_frac(k));

    front = d.ln_frontsector(li);
    back = d.ln_backsector(li);

    if d.sec_floorheight(front) ~= d.sec_floorheight(back)
        slope = FixedDiv(wrap32(d.openbottom - d.shootz), dist);
        if slope > d.bottomslope
            d.bottomslope = slope;
        end
    end

    if d.sec_ceilingheight(front) ~= d.sec_ceilingheight(back)
        slope = FixedDiv(wrap32(d.opentop - d.shootz), dist);
        if slope < d.topslope
            d.topslope = slope;
        end
    end

    if d.topslope <= d.bottomslope
        r = false;  % stop
        return;
    end

    r = true;   % shot continues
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

if thingtopslope < d.bottomslope
    r = true;   % shot over the thing
    return;
end

thingbottomslope = FixedDiv(wrap32(d.mo_z(th) - d.shootz), dist);

if thingbottomslope > d.topslope
    r = true;   % shot under the thing
    return;
end

% this thing can be hit!
if thingtopslope > d.topslope
    thingtopslope = d.topslope;
end

if thingbottomslope < d.bottomslope
    thingbottomslope = d.bottomslope;
end

d.aimslope = fix(wrap32(thingtopslope + thingbottomslope) / 2);
d.linetarget = th;

r = false;  % don't go any farther
end
