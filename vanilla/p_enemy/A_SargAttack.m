function A_SargAttack(d, actor)
%A_SARGATTACK  A demon bites.
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);
if P_CheckMeleeRange(d, actor)
    damage = (mod(P_Random(d), 10) + 1) * 4;
    P_DamageMobj(d, d.mo_target(actor), actor, actor, damage);
end
end
