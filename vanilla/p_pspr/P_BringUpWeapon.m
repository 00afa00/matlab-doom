function P_BringUpWeapon(d, p)
%P_BRINGUPWEAPON  Starts bringing the pending weapon up from the bottom of the screen.
E = d.E;
if d.pl_pendingweapon(p) == E.wp_nochange
    d.pl_pendingweapon(p) = d.pl_readyweapon(p);
end

if d.pl_pendingweapon(p) == E.wp_chainsaw
    S_StartSound(d, d.pl_mo(p), E.sfx_sawup);
end

newstate = d.wi_upstate(d.pl_pendingweapon(p) + 1);

d.pl_pendingweapon(p) = E.wp_nochange;
d.psp_sy(p, 1) = 128 * 65536;    % WEAPONBOTTOM

P_SetPsprite(d, p, 1, newstate);
end
