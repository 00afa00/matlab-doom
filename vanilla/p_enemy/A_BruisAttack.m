function A_BruisAttack(d, actor)
%A_BRUISATTACK  A baron or knight claws or fires. It does not face the target first.
E = d.E;
if d.mo_target(actor) == 0
    return;
end

if P_CheckMeleeRange(d, actor)
    S_StartSound(d, actor, E.sfx_claw);
    damage = (mod(P_Random(d), 8) + 1) * 10;
    P_DamageMobj(d, d.mo_target(actor), actor, actor, damage);
    return;
end

% launch a missile
P_SpawnMissile(d, actor, d.mo_target(actor), E.MT_BRUISERSHOT);
end
