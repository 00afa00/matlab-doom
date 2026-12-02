function F_TextWrite(d)
%F_TEXTWRITE  The text on its tiled background.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
% erase the entire screen to a tiled background
src = W_CacheLumpName(d, d.finaleflat);
tile = reshape(src(1:4096), 64, 64)';
d.scr0 = tile(mod(0:199, 64) + 1, [1:64, 1:64, 1:64, 1:64, 1:64]);

% draw some of the text onto the screen
cx = 10;
cy = 10;
ch = double(d.finaletext);
at = 0;
count = fix((d.finalecount - 10) / 3);
if count < 0
    count = 0;
end
n = numel(ch);
while count > 0
    count = count - 1;
    at = at + 1;
    if at > n
        break;
    end
    c = ch(at);
    if c == 10
        cx = 10;
        cy = cy + 11;
        continue;
    end
    if c >= 97 && c <= 122, c = c - 32; end
    c = c - E.HU_FONTSTART;
    if c < 0 || c >= E.HU_FONTSIZE
        cx = cx + 4;
        continue;
    end
    w = d.m_fontwidth(c + 1);
    if cx + w > 320
        break;
    end
    V_DrawPatch(d, cx, cy, 0, d.m_fontlump(c + 1));
    cx = cx + w;
end
end
