function P_FireWeapon(d, p)
%P_FIREWEAPON  Start the attack of the ready weapon, if there is ammo.
if ~P_CheckAmmo(d, p)
    return;
end

P_SetMobjState(d, d.pl_mo(p), d.E.S_PLAY_ATK1);
newstate = d.wi_atkstate(d.pl_readyweapon(p) + 1);
P_SetPsprite(d, p, 1, newstate);
P_NoiseAlert(d, d.pl_mo(p), d.pl_mo(p));
end
