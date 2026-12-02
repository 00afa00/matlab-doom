function A_Fire(d, actor)
%A_FIRE  Keep fire in front of player unless out of sight.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

dest = d.mo_tracer(actor);
if dest == 0
    return;
end

% don't move it if the vile lost sight
if ~P_CheckSight(d, d.mo_target(actor), dest)
    return;
end

an = floor(d.mo_angle(dest) / 524288);

P_UnsetThingPosition(d, actor);
d.mo_x(actor) = wrap32(d.mo_x(dest) + FixedMul(1572864, d.finecosine(an + 1)));     % 24*FRACUNIT
d.mo_y(actor) = wrap32(d.mo_y(dest) + FixedMul(1572864, d.finesine(an + 1)));
d.mo_z(actor) = d.mo_z(dest);
P_SetThingPosition(d, actor);
end
