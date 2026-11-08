function A_FatRaise(d, actor)
%A_FATRAISE  A mancubus raises its arms.
A_FaceTarget(d, actor);
S_StartSound(d, actor, d.E.sfx_manatk);
end
