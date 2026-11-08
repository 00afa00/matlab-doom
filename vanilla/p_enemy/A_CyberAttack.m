function A_CyberAttack(d, actor)
%A_CYBERATTACK  A cyberdemon fires a rocket.
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);
P_SpawnMissile(d, actor, d.mo_target(actor), d.E.MT_ROCKET);
end
