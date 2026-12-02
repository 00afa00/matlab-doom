function it = HUlib_resetIText(d, it)
%HULIB_RESETITEXT  Clear the line. Resets the left margin as well.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

it.lm = 0;
it.l = HUlib_clearTextLine(d, it.l);
end
