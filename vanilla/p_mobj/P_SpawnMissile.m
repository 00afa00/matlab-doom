function th = P_SpawnMissile(d, source, dest, type)
%P_SPAWNMISSILE  Launch a missile from a mobj at another. Returns the missile's id.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
th = P_SpawnMobj(d, d.mo_x(source), d.mo_y(source), wrap32(d.mo_z(source) + 2097152), type);

if d.mi_seesound(type + 1)
    S_StartSound(d, th, d.mi_seesound(type + 1));
end

d.mo_target(th) = source;   % where it came from
an = R_PointToAngle2(d, d.mo_x(source), d.mo_y(source), d.mo_x(dest), d.mo_y(dest));

% fuzzy player
if bitand(d.mo_flags(dest), E.MF_SHADOW)
    r1 = P_Random(d);
    r2 = P_Random(d);
    an = mod(an + (r1 - r2) * 1048576, 4294967296);
end

d.mo_angle(th) = an;
an = floor(an / 524288);
d.mo_momx(th) = FixedMul(d.mi_speed(type + 1), d.finecosine(an + 1));
d.mo_momy(th) = FixedMul(d.mi_speed(type + 1), d.finesine(an + 1));

dist = P_AproxDistance(wrap32(d.mo_x(dest) - d.mo_x(source)), wrap32(d.mo_y(dest) - d.mo_y(source)));
dist = fix(dist / d.mi_speed(type + 1));

if dist < 1
    dist = 1;
end

d.mo_momz(th) = fix(wrap32(d.mo_z(dest) - d.mo_z(source)) / dist);
P_CheckMissileSpawn(d, th);
end
