function A_FirePlasma(d, p, psp) %#ok<INUSD>
%A_FIREPLASMA  Plasma gun attack.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

ammo = d.wi_ammo(d.pl_readyweapon(p) + 1);
d.pl_ammo(p, ammo + 1) = d.pl_ammo(p, ammo + 1) - 1;

P_SetPsprite(d, p, 2, d.wi_flashstate(d.pl_readyweapon(p) + 1) + bitand(P_Random(d), 1));

P_SpawnPlayerMissile(d, d.pl_mo(p), d.E.MT_PLASMA);
end
