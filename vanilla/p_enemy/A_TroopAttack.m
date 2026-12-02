function A_TroopAttack(d, actor)
%A_TROOPATTACK  An imp claws or throws a fireball.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);
if P_CheckMeleeRange(d, actor)
    S_StartSound(d, actor, E.sfx_claw);
    damage = (mod(P_Random(d), 8) + 1) * 3;
    P_DamageMobj(d, d.mo_target(actor), actor, actor, damage);
    return;
end

% launch a missile
P_SpawnMissile(d, actor, d.mo_target(actor), E.MT_TROOPSHOT);
end
