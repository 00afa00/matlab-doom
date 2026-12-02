function A_SPosAttack(d, actor)
%A_SPOSATTACK  A shotgun guy fires three pellets.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if d.mo_target(actor) == 0
    return;
end

S_StartSound(d, actor, E.sfx_shotgn);
A_FaceTarget(d, actor);
bangle = d.mo_angle(actor);
slope = P_AimLineAttack(d, actor, bangle, E.MISSILERANGE);

for i = 0:2
    r1 = P_Random(d);
    r2 = P_Random(d);
    angle = mod(bangle + (r1 - r2) * 1048576, 4294967296);
    damage = (mod(P_Random(d), 5) + 1) * 3;
    P_LineAttack(d, actor, angle, E.MISSILERANGE, slope, damage);
end
end
