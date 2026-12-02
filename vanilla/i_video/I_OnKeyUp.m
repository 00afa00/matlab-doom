function I_OnKeyUp(d, ev)
%I_ONKEYUP  A key release in the window.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

key = xlatekey(d, ev);
if key == 0, return; end
if key == d.E.KEY_RALT, d.i_alttimer = []; end
d.i_keydown(key) = false;
I_QueueEvent(d, d.E.ev_keyup, key, 0, 0);
end
