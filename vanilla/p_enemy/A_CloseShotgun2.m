function A_CloseShotgun2(d, p, psp)
%A_CLOSESHOTGUN2  The super shotgun closes, and may fire again.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

S_StartSound(d, d.pl_mo(p), d.E.sfx_dbcls);
A_ReFire(d, p, psp);
end
