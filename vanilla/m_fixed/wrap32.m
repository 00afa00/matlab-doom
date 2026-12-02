function v = wrap32(v)
%WRAP32  What a C int holds after overflow.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if v >= 2147483648 || v < -2147483648
    v = mod(v + 2147483648, 4294967296) - 2147483648;
end
end
