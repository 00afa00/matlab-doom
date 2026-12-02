function r = FixedDiv(a, b)
%FIXEDDIV  (a << 16) / b on 32-bit integers, saturating as Doom does on overflow.
%   abs of the most negative integer stays negative in C, so that case is kept.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

absA = abs(a);
if a == -2147483648, absA = a; end
absB = abs(b);
if b == -2147483648, absB = b; end
if floor(absA / 16384) >= absB
    if (a < 0) ~= (b < 0)
        r = -2147483648;
    else
        r = 2147483647;
    end
    return;
end
% The nearest integer is at least 2^-47 away in relative terms, so doubles truncate
% exactly as the C calculation does.
r = fix(a / b * 65536);
end
