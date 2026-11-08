function A_BspiAttack(d, actor)
%A_BSPIATTACK  An arachnotron fires.
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);

% launch a missile
P_SpawnMissile(d, actor, d.mo_target(actor), d.E.MT_ARACHPLAZ);
end
