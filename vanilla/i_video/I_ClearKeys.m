function I_ClearKeys(d)
%I_CLEARKEYS  Lets go of every key the game thinks is held. The window does not see a key
%   released after it has lost the focus, and the player would otherwise keep walking.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for key = find(d.i_keydown)
    d.i_keydown(key) = false;
    I_QueueEvent(d, d.E.ev_keyup, key, 0, 0);
end
d.i_alttimer = [];
end
