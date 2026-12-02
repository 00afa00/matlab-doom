function R_FillBackScreen(d)
%R_FILLBACKSCREEN  Fills the back screen with a pattern for variable screen sizes, with a beveled edge.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.scaledviewwidth == 320
    return;
end

if strcmp(d.gamemode, 'commercial')
    name = 'GRNROCK';           % DOOM II border patch
else
    name = 'FLOOR7_2';          % DOOM border patch
end

src = W_CacheLumpName(d, name);
tile = reshape(src(1:4096), 64, 64)';   % tile(y + 1, x + 1)
d.scr1(1:168, 1:320) = tile(mod(0:167, 64) + 1, mod(0:319, 64) + 1);

viewwindowx = d.viewwindowx;
viewwindowy = d.viewwindowy;
scaledviewwidth = d.scaledviewwidth;
viewheight = d.viewheight;

patch = W_CachePatch(d, 'brdr_t');
for x = 0 : 8 : scaledviewwidth - 1
    V_DrawPatch(d, viewwindowx + x, viewwindowy - 8, 1, patch);
end
patch = W_CachePatch(d, 'brdr_b');
for x = 0 : 8 : scaledviewwidth - 1
    V_DrawPatch(d, viewwindowx + x, viewwindowy + viewheight, 1, patch);
end
patch = W_CachePatch(d, 'brdr_l');
for y = 0 : 8 : viewheight - 1
    V_DrawPatch(d, viewwindowx - 8, viewwindowy + y, 1, patch);
end
patch = W_CachePatch(d, 'brdr_r');
for y = 0 : 8 : viewheight - 1
    V_DrawPatch(d, viewwindowx + scaledviewwidth, viewwindowy + y, 1, patch);
end

% Draw beveled edge.
V_DrawPatch(d, viewwindowx - 8, viewwindowy - 8, 1, 'brdr_tl');
V_DrawPatch(d, viewwindowx + scaledviewwidth, viewwindowy - 8, 1, 'brdr_tr');
V_DrawPatch(d, viewwindowx - 8, viewwindowy + viewheight, 1, 'brdr_bl');
V_DrawPatch(d, viewwindowx + scaledviewwidth, viewwindowy + viewheight, 1, 'brdr_br');
end
