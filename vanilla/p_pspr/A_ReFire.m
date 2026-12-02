function A_ReFire(d, p, psp) %#ok<INUSD>
%A_REFIRE  The player can re-fire the weapon without lowering it entirely.
% check for fire
%  (if a weaponchange is pending, let it go through instead)

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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
