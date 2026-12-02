function A_Light2(d, p, psp) %#ok<INUSD>
%A_LIGHT2  Two levels of extra light from the weapon.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.pl_extralight(p) = 2;
end
