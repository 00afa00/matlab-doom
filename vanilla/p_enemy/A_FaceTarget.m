function A_FaceTarget(d, actor)
%A_FACETARGET  Turn to the target. A target with the shadow flag is hard to face.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if d.mo_target(actor) == 0
    return;
end

d.mo_flags(actor) = d.mo_flags(actor) - bitand(d.mo_flags(actor), E.MF_AMBUSH);

target = d.mo_target(actor);
d.mo_angle(actor) = R_PointToAngle2(d, d.mo_x(actor), d.mo_y(actor), d.mo_x(target), d.mo_y(target));

if bitand(d.mo_flags(d.mo_target(actor)), E.MF_SHADOW)
    r1 = P_Random(d);
    r2 = P_Random(d);
    d.mo_angle(actor) = mod(d.mo_angle(actor) + (r1 - r2) * 2097152, 4294967296);
end
end
