function A_Tracer(d, actor)
%A_TRACER  Steer a revenant's rocket towards its target, trailing smoke.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
TRACEANGLE = 201326592;     % 0xc000000

if bitand(d.gametic, 3)
    return;
end

% spawn a puff of smoke behind the rocket
P_SpawnPuff(d, d.mo_x(actor), d.mo_y(actor), d.mo_z(actor));

th = P_SpawnMobj(d, wrap32(d.mo_x(actor) - d.mo_momx(actor)), ...
    wrap32(d.mo_y(actor) - d.mo_momy(actor)), d.mo_z(actor), E.MT_SMOKE);

d.mo_momz(th) = 65536;
d.mo_tics(th) = d.mo_tics(th) - bitand(P_Random(d), 3);
if d.mo_tics(th) < 1
    d.mo_tics(th) = 1;
end

% adjust direction
dest = d.mo_tracer(actor);

if dest == 0 || d.mo_health(dest) <= 0
    return;
end

% change angle
exact = R_PointToAngle2(d, d.mo_x(actor), d.mo_y(actor), d.mo_x(dest), d.mo_y(dest));

if exact ~= d.mo_angle(actor)
    if mod(exact - d.mo_angle(actor), 4294967296) > 2147483648
        d.mo_angle(actor) = mod(d.mo_angle(actor) - TRACEANGLE, 4294967296);
        if mod(exact - d.mo_angle(actor), 4294967296) < 2147483648
            d.mo_angle(actor) = exact;
        end
    else
        d.mo_angle(actor) = mod(d.mo_angle(actor) + TRACEANGLE, 4294967296);
        if mod(exact - d.mo_angle(actor), 4294967296) > 2147483648
            d.mo_angle(actor) = exact;
        end
    end
end

exact = floor(d.mo_angle(actor) / 524288);
speed = d.mi_speed(d.mo_type(actor) + 1);
d.mo_momx(actor) = FixedMul(speed, d.finecosine(exact + 1));
d.mo_momy(actor) = FixedMul(speed, d.finesine(exact + 1));

% change slope
dist = P_AproxDistance(wrap32(d.mo_x(dest) - d.mo_x(actor)), wrap32(d.mo_y(dest) - d.mo_y(actor)));

dist = fix(dist / speed);

if dist < 1
    dist = 1;
end
slope = fix(wrap32(d.mo_z(dest) + 2621440 - d.mo_z(actor)) / dist);     % 40*FRACUNIT

if slope < d.mo_momz(actor)
    d.mo_momz(actor) = d.mo_momz(actor) - 8192;     % FRACUNIT/8
else
    d.mo_momz(actor) = d.mo_momz(actor) + 8192;
end
end
