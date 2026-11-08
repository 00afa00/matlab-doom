function A_FirePlasma(d, p, psp) %#ok<INUSD>
%A_FIREPLASMA  Plasma gun attack.
ammo = d.wi_ammo(d.pl_readyweapon(p) + 1);
d.pl_ammo(p, ammo + 1) = d.pl_ammo(p, ammo + 1) - 1;

P_SetPsprite(d, p, 2, d.wi_flashstate(d.pl_readyweapon(p) + 1) + bitand(P_Random(d), 1));

P_SpawnPlayerMissile(d, d.pl_mo(p), d.E.MT_PLASMA);
end
