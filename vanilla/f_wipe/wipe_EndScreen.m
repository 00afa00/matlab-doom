function wipe_EndScreen(d, x, y, width, height) %#ok<INUSD>
%WIPE_ENDSCREEN  Keep the new screen, and restore the old. wipe_scr_end is screens[3].

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.scr3 = d.scr0;
d.scr0 = d.scr2;                            % restore start scr.
end
