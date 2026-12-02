function AM_Stop(d)
%AM_STOP  Close the automap.
%   C's event here is { 0, ev_keyup, AM_MSGEXITED }, which has one value too many at the front.
%   So it is a key press of key 1 as far as ST_Responder can tell, and that is kept: it resets
%   the cheats being typed, and the status bar never hears that the automap was closed.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

ev_keydown = 0;
ev_keyup = 1;
AM_MSGEXITED = 97 * 16777216 + 109 * 65536 + 120 * 256;
d.automapactive = false;
ST_Responder(d, struct('type', ev_keydown, 'data1', ev_keyup, 'data2', AM_MSGEXITED, 'data3', 0));
d.am_stopped = true;
end
