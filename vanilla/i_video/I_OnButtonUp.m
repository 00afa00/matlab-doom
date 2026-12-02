function I_OnButtonUp(d)
%I_ONBUTTONUP  A button let go. MATLAB does not say which, so with two held both are let go.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.i_buttons == 0, return; end
d.i_buttons = 0;
I_QueueEvent(d, d.E.ev_mouse, 0, 0, 0);
end
