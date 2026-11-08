function A_SkelWhoosh(d, actor)
%A_SKELWHOOSH  A revenant swings.
if d.mo_target(actor) == 0
    return;
end
A_FaceTarget(d, actor);
S_StartSound(d, actor, d.E.sfx_skeswg);
end
