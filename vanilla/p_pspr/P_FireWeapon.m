function P_FireWeapon(d, p)
%P_FIREWEAPON  Start the attack of the ready weapon, if there is ammo.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~P_CheckAmmo(d, p)
    return;
end

P_SetMobjState(d, d.pl_mo(p), d.E.S_PLAY_ATK1);
newstate = d.wi_atkstate(d.pl_readyweapon(p) + 1);
P_SetPsprite(d, p, 1, newstate);
P_NoiseAlert(d, d.pl_mo(p), d.pl_mo(p));
end
