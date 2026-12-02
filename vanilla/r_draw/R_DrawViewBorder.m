function R_DrawViewBorder(d)
%R_DRAWVIEWBORDER  Draws the border around the view for different size windows.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.scaledviewwidth == 320
    return;
end

viewheight = d.viewheight;
top = fix((200 - 32 - viewheight) / 2);
side = fix((320 - d.scaledviewwidth) / 2);

% copy top and one line of left side
R_VideoErase(d, 0, top * 320 + side);

% copy one line of right side and bottom
ofs = (viewheight + top) * 320 - side;
R_VideoErase(d, ofs, top * 320 + side);

% copy sides using wraparound
ofs = top * 320 + 320 - side;
side = side * 2;

for i = 1 : viewheight - 1
    R_VideoErase(d, ofs, side);
    ofs = ofs + 320;
end
end
