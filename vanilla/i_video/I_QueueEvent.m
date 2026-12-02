function I_QueueEvent(d, type, data1, data2, data3)
%I_QUEUEEVENT  Puts an event in the queue that I_StartTic empties.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.i_evq(end + 1, :) = [type data1 data2 data3];
end
