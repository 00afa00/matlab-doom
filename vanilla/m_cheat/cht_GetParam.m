function [cht, buffer] = cht_GetParam(d, cht) %#ok<INUSL>
%CHT_GETPARAM  Take the characters typed for a cheat's parameter, and clear them.
%   buffer holds C's signed chars. C's buffer has room for 3, here 0 where C leaves it unset.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

buffer = zeros(1, 3);
p = 1;
while cht.sequence(p) ~= 1
    p = p + 1;
end
p = p + 1;

b = 1;
while true
    c = double(cht.sequence(p));
    if c >= 128
        buffer(b) = c - 256;
    else
        buffer(b) = c;
    end
    b = b + 1;
    cht.sequence(p) = 0;
    p = p + 1;
    if ~(c ~= 0 && cht.sequence(p) ~= 255), break; end
end

if cht.sequence(p) == 255
    buffer(b) = 0;
end
end
