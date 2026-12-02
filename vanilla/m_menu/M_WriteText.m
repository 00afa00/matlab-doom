function M_WriteText(d, x, y, string)
%M_WRITETEXT  Write a string using the hu_font.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

cx = x;
cy = y;
ch = double(string);
for i = 1:numel(ch)
    c = ch(i);
    if c == 10
        cx = x;
        cy = cy + 12;
        continue;
    end
    if c >= 97 && c <= 122, c = c - 32; end
    c = c - 33;                             % HU_FONTSTART
    if c < 0 || c >= 63                     % HU_FONTSIZE
        cx = cx + 4;
        continue;
    end
    w = d.m_fontwidth(c + 1);
    if cx + w > 320
        break;
    end
    V_DrawPatchDirect(d, cx, cy, 0, d.m_fontlump(c + 1));
    cx = cx + w;
end
end
