function A_SpidRefire(d, actor)
%A_SPIDREFIRE  Keep firing unless the target got out of sight.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

A_FaceTarget(d, actor);

if P_Random(d) < 10
    return;
end

if d.mo_target(actor) == 0 || d.mo_health(d.mo_target(actor)) <= 0 ...
        || ~P_CheckSight(d, actor, d.mo_target(actor))
    P_SetMobjState(d, actor, d.mi_seestate(d.mo_type(actor) + 1));
end
end
