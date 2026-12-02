function A_SkelMissile(d, actor)
%A_SKELMISSILE  A revenant fires a homing rocket.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);
d.mo_z(actor) = wrap32(d.mo_z(actor) + 1048576);    % so missile spawns higher
mo = P_SpawnMissile(d, actor, d.mo_target(actor), d.E.MT_TRACER);
d.mo_z(actor) = wrap32(d.mo_z(actor) - 1048576);    % back to normal

d.mo_x(mo) = wrap32(d.mo_x(mo) + d.mo_momx(mo));
d.mo_y(mo) = wrap32(d.mo_y(mo) + d.mo_momy(mo));
d.mo_tracer(mo) = d.mo_target(actor);
end
