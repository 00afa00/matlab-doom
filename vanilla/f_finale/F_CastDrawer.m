function F_CastDrawer(d)
%F_CASTDRAWER  The monster on show, with its name.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
% erase the entire screen to a background
V_DrawPatch(d, 0, 0, 0, 'BOSSBACK');

F_CastPrint(d, d.castorder{d.castnum + 1, 1});

% draw the current frame in the middle of the screen
sprite = d.st_sprite(d.caststate + 1);
frame = bitand(d.st_frame(d.caststate + 1), E.FF_FRAMEMASK);
lump = d.spr_lump{sprite + 1}(frame + 1, 1);
flip = d.spr_flip{sprite + 1}(frame + 1, 1);
if flip
    V_DrawPatchFlipped(d, 160, 170, 0, lump + d.firstspritelump);
else
    V_DrawPatch(d, 160, 170, 0, lump + d.firstspritelump);
end
end

function F_CastPrint(d, text)
E = d.E;
c = double(upper(text)) - E.HU_FONTSTART;
good = c >= 0 & c < E.HU_FONTSIZE;
widths = 4 * ones(size(c));
widths(good) = d.m_fontwidth(c(good) + 1);
% draw it
cx = 160 - fix(sum(widths) / 2);
for k = 1:numel(c)
    if good(k)
        V_DrawPatch(d, cx, 180, 0, d.m_fontlump(c(k) + 1));
    end
    cx = cx + widths(k);
end
end
