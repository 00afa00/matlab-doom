function D_PostEvent(d, type, data1, data2, data3)
%D_POSTEVENT  Called by the I/O functions when input is detected.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

h = d.eventhead + 1;
d.ev_type(h) = type;
d.ev_data1(h) = data1;
d.ev_data2(h) = data2;
d.ev_data3(h) = data3;
d.eventhead = bitand(d.eventhead + 1, 63);
end
