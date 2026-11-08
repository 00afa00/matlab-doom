function P_DropWeapon(d, p)
%P_DROPWEAPON  Player died, so put the weapon away.
P_SetPsprite(d, p, 1, d.wi_downstate(d.pl_readyweapon(p) + 1));
end
