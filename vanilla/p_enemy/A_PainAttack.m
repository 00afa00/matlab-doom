function A_PainAttack(d, actor)
%A_PAINATTACK  Spawn a lost soul and launch it at the target.
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);
A_PainShootSkull(d, actor, d.mo_angle(actor));
end
