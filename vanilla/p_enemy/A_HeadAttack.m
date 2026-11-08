function A_HeadAttack(d, actor)
%A_HEADATTACK  A cacodemon bites or fires.
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);
if P_CheckMeleeRange(d, actor)
    damage = (mod(P_Random(d), 6) + 1) * 10;
    P_DamageMobj(d, d.mo_target(actor), actor, actor, damage);
    return;
end

% launch a missile
P_SpawnMissile(d, actor, d.mo_target(actor), d.E.MT_HEADSHOT);
end
