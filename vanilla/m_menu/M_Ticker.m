function M_Ticker(d)
%M_TICKER  The skull's animation.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.skullAnimCounter = d.skullAnimCounter - 1;
if d.skullAnimCounter <= 0
    d.whichSkull = bitxor(d.whichSkull, 1);
    d.skullAnimCounter = 8;
end
end
