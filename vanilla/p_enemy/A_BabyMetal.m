function A_BabyMetal(d, mo)
%A_BABYMETAL  An arachnotron's footstep.
S_StartSound(d, mo, d.E.sfx_bspwlk);
A_Chase(d, mo);
end
