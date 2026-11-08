function A_PosAttack(d, actor)
%A_POSATTACK  A zombieman fires.
E = d.E;
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);
angle = d.mo_angle(actor);
slope = P_AimLineAttack(d, actor, angle, E.MISSILERANGE);

S_StartSound(d, actor, E.sfx_pistol);
r1 = P_Random(d);
r2 = P_Random(d);
angle = mod(angle + (r1 - r2) * 1048576, 4294967296);
damage = (mod(P_Random(d), 5) + 1) * 3;
P_LineAttack(d, actor, angle, E.MISSILERANGE, slope, damage);
end
