function A_VileTarget(d, actor)
%A_VILETARGET  Spawn the hellfire.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);

% The target's x is given twice. This is what C does.
target = d.mo_target(actor);
fog = P_SpawnMobj(d, d.mo_x(target), d.mo_x(target), d.mo_z(target), d.E.MT_FIRE);

d.mo_tracer(actor) = fog;
d.mo_target(fog) = actor;
d.mo_tracer(fog) = d.mo_target(actor);
A_Fire(d, fog);
end
