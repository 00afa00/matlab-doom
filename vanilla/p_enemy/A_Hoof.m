function A_Hoof(d, mo)
%A_HOOF  A cyberdemon's step.
S_StartSound(d, mo, d.E.sfx_hoof);
A_Chase(d, mo);
end
