function A_Metal(d, mo)
%A_METAL  A metal footstep.
S_StartSound(d, mo, d.E.sfx_metal);
A_Chase(d, mo);
end
