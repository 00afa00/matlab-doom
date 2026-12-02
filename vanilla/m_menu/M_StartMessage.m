function M_StartMessage(d, string, routine, input)
%M_STARTMESSAGE  Show a message, perhaps waiting for an answer.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.messageLastMenuActive = d.menuactive;
d.messageToPrint = 1;
d.messageString = string;
d.messageRoutine = routine;
d.messageNeedsInput = input;
d.menuactive = true;
end
