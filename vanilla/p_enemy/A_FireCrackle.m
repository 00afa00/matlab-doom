function A_FireCrackle(d, actor)
%A_FIRECRACKLE  The arch-vile's fire burns.
S_StartSound(d, actor, d.E.sfx_flame);
A_Fire(d, actor);
end
