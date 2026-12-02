function M_StopMessage(d)
%M_STOPMESSAGE  Put a message away.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.menuactive = d.messageLastMenuActive;
d.messageToPrint = 0;
end
