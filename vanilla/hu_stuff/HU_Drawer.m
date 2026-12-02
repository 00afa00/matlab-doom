function HU_Drawer(d)
%HU_DRAWER  Draw the message, the chat line, and the map's title on the automap.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

HUlib_drawSText(d, d.w_message);
HUlib_drawIText(d, d.w_chat);
if d.automapactive
    HUlib_drawTextLine(d, d.w_title, false);
end
end
