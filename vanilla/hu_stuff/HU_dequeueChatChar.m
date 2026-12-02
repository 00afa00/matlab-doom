function c = HU_dequeueChatChar(d)
%HU_DEQUEUECHATCHAR  The next chat character to send, or 0.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.hu_head ~= d.hu_tail
    c = d.chatchars(d.hu_tail + 1);
    d.hu_tail = mod(d.hu_tail + 1, 128);
else
    c = 0;
end
end
