function HU_Erase(d)
%HU_ERASE  Erase the text from the border around the view.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.w_message = HUlib_eraseSText(d, d.w_message);
d.w_chat = HUlib_eraseIText(d, d.w_chat);
d.w_title = HUlib_eraseTextLine(d, d.w_title);
end
