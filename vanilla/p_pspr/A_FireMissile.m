function A_FireMissile(d, p, psp) %#ok<INUSD>
%A_FIREMISSILE  Rocket launcher attack.
ammo = d.wi_ammo(d.pl_readyweapon(p) + 1);
d.pl_ammo(p, ammo + 1) = d.pl_ammo(p, ammo + 1) - 1;
P_SpawnPlayerMissile(d, d.pl_mo(p), d.E.MT_ROCKET);
end
