function P_DropWeapon(d, p)
%P_DROPWEAPON  Player died, so put the weapon away.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

P_SetPsprite(d, p, 1, d.wi_downstate(d.pl_readyweapon(p) + 1));
end
