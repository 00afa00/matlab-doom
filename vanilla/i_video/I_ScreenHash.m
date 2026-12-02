function sum = I_ScreenHash(d)
%I_SCREENHASH  The reference program's sum = sum * 31 + pixel, row after row, in 32 bits.
%   The same sum is the dot product with the powers of 31 modulo 2^32. A block of 8000 pixels
%   stays below 2^53, so doubles hold its dot product exactly.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if isempty(d.i_hashpow)
    pow = zeros(64000, 1);
    p = 1;
    for k = 64000:-1:1
        pow(k) = p;
        p = mod(p * 31, 4294967296);
    end
    d.i_hashpow = pow;
end
scr = double(d.scr0');
scr = scr(:);
sum = 0;
for first = 1:8000:64000
    sum = sum + mod(d.i_hashpow(first:first + 7999)' * scr(first:first + 7999), 4294967296);
end
sum = mod(sum, 4294967296);
end
