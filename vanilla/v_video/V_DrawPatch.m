function V_DrawPatch(d, x, y, scrn, patch)
%V_DRAWPATCH  Masks a column based picture to a screen. patch: name, lump number or W_CachePatch's struct.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

P = W_CachePatch(d, patch);
y = y - P.topoffset;
x = x - P.leftoffset;
if x < 0 || x + P.width > 320 || y < 0 || y + P.height > 200 || scrn < 0 || scrn > 4
    % No I_Error abort, as in C: a bad patch is ignored.
    return;
end
ind = (x + P.x) * 200 + y + P.y + 1;
switch scrn
    case 0, d.scr0(ind) = P.v;
    case 1, d.scr1(ind) = P.v;
    case 2, d.scr2(ind) = P.v;
    case 3, d.scr3(ind) = P.v;
    case 4, d.scr4(ind) = P.v;
end
end
