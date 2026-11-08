function A_FirePistol(d, p, psp) %#ok<INUSD>
%A_FIREPISTOL  Pistol attack.
mo = d.pl_mo(p);
S_StartSound(d, mo, d.E.sfx_pistol);

P_SetMobjState(d, mo, d.E.S_PLAY_ATK2);
ammo = d.wi_ammo(d.pl_readyweapon(p) + 1);
d.pl_ammo(p, ammo + 1) = d.pl_ammo(p, ammo + 1) - 1;

P_SetPsprite(d, p, 2, d.wi_flashstate(d.pl_readyweapon(p) + 1));

P_BulletSlope(d, mo);
P_GunShot(d, mo, ~d.pl_refire(p));
end
