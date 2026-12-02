function HU_queueChatChar(d, c)
%HU_QUEUECHATCHAR  Add a character to the queue of chat to send. QUEUESIZE is 128.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if mod(d.hu_head + 1, 128) == d.hu_tail
    d.pl_message{d.hu_plr} = dstrings().HUSTR_MSGU;
else
    d.chatchars(d.hu_head + 1) = c;
    d.hu_head = mod(d.hu_head + 1, 128);
end
end
