function A_SkelFist(d, actor)
%A_SKELFIST  A revenant punches.
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);

if P_CheckMeleeRange(d, actor)
    damage = (mod(P_Random(d), 10) + 1) * 6;
    S_StartSound(d, actor, d.E.sfx_skepch);
    P_DamageMobj(d, d.mo_target(actor), actor, actor, damage);
end
end
