function R_InitTranslationTables(d)
%R_INITTRANSLATIONTABLES  Tables that map the green color ramp to gray, brown, red.
%   translationtables(table * 256 + color + 1)

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

t = uint8(repmat((0:255)', 3, 1));
for i = 0:255
    if i >= 112 && i <= 127
        % map green ramp to gray, brown, red
        low = bitand(i, 15);
        t(i + 1) = 96 + low;
        t(i + 257) = 64 + low;
        t(i + 513) = 32 + low;
    end
end
d.translationtables = t;
end
