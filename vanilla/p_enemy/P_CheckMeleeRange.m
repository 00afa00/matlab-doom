function r = P_CheckMeleeRange(d, actor)
%P_CHECKMELEERANGE  True if the actor's target is close enough to hit and in sight.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.mo_target(actor) == 0
    r = false;
    return;
end

pl = d.mo_target(actor);
dist = P_AproxDistance(wrap32(d.mo_x(pl) - d.mo_x(actor)), wrap32(d.mo_y(pl) - d.mo_y(actor)));

% MELEERANGE - 20*FRACUNIT + pl->info->radius
if dist >= 2883584 + d.mi_radius(d.mo_type(pl) + 1)
    r = false;
    return;
end

if ~P_CheckSight(d, actor, d.mo_target(actor))
    r = false;
    return;
end

r = true;
end
