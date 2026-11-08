function A_GunFlash(d, p, psp) %#ok<INUSD>
%A_GUNFLASH  Player attack frame, and the muzzle flash of the ready weapon.
P_SetMobjState(d, d.pl_mo(p), d.E.S_PLAY_ATK2);
P_SetPsprite(d, p, 2, d.wi_flashstate(d.pl_readyweapon(p) + 1));
end
