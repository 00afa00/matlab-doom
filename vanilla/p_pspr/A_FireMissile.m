function A_FireMissile(d, p, psp) %#ok<INUSD>
%A_FIREMISSILE  Rocket launcher attack.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

ammo = d.wi_ammo(d.pl_readyweapon(p) + 1);
d.pl_ammo(p, ammo + 1) = d.pl_ammo(p, ammo + 1) - 1;
P_SpawnPlayerMissile(d, d.pl_mo(p), d.E.MT_ROCKET);
end
