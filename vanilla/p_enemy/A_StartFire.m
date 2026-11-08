function A_StartFire(d, actor)
%A_STARTFIRE  The arch-vile's fire starts.
S_StartSound(d, actor, d.E.sfx_flamst);
A_Fire(d, actor);
end
