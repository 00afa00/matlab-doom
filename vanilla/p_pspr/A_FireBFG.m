function A_FireBFG(d, p, psp) %#ok<INUSD>
%A_FIREBFG  BFG attack.
ammo = d.wi_ammo(d.pl_readyweapon(p) + 1);
d.pl_ammo(p, ammo + 1) = d.pl_ammo(p, ammo + 1) - 40;    % BFGCELLS
P_SpawnPlayerMissile(d, d.pl_mo(p), d.E.MT_BFG);
end
