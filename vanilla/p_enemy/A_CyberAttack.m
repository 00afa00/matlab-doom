function A_CyberAttack(d, actor)
%A_CYBERATTACK  A cyberdemon fires a rocket.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);
P_SpawnMissile(d, actor, d.mo_target(actor), d.E.MT_ROCKET);
end
