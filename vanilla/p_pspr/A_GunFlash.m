function A_GunFlash(d, p, psp) %#ok<INUSD>
%A_GUNFLASH  Player attack frame, and the muzzle flash of the ready weapon.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

P_SetMobjState(d, d.pl_mo(p), d.E.S_PLAY_ATK2);
P_SetPsprite(d, p, 2, d.wi_flashstate(d.pl_readyweapon(p) + 1));
end
