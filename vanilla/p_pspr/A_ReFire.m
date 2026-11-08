function A_ReFire(d, p, psp) %#ok<INUSD>
%A_REFIRE  The player can re-fire the weapon without lowering it entirely.
% check for fire
%  (if a weaponchange is pending, let it go through instead)
if bitand(d.cmd_buttons(p), d.E.BT_ATTACK) ...
        && d.pl_pendingweapon(p) == d.E.wp_nochange ...
        && d.pl_health(p)
    d.pl_refire(p) = d.pl_refire(p) + 1;
    P_FireWeapon(d, p);
else
    d.pl_refire(p) = 0;
    P_CheckAmmo(d, p);
end
end
