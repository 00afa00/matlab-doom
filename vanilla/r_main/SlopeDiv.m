function r = SlopeDiv(num, den)
%SLOPEDIV  The index into tantoangle. Arguments are unsigned in C.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if den < 512
    r = 2048;
    return;
end
q = floor(mod(num * 8, 4294967296) / floor(den / 256));
if q <= 2048
    r = q;
else
    r = 2048;
end
end
