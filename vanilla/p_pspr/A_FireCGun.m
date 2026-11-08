function A_FireCGun(d, p, psp)
%A_FIRECGUN  Chaingun attack.
mo = d.pl_mo(p);
S_StartSound(d, mo, d.E.sfx_pistol);

ammo = d.wi_ammo(d.pl_readyweapon(p) + 1);
if ~d.pl_ammo(p, ammo + 1)
    return;
end

P_SetMobjState(d, mo, d.E.S_PLAY_ATK2);
d.pl_ammo(p, ammo + 1) = d.pl_ammo(p, ammo + 1) - 1;

P_SetPsprite(d, p, 2, ...
    d.wi_flashstate(d.pl_readyweapon(p) + 1) + d.psp_state(p, psp) - d.E.S_CHAIN1);

P_BulletSlope(d, mo);

P_GunShot(d, mo, ~d.pl_refire(p));
end
