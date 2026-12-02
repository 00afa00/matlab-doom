function A_Explode(d, thingy)
%A_EXPLODE  Blast damage around a mobj, credited to its target.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

P_RadiusAttack(d, thingy, d.mo_target(thingy), 128);
end
