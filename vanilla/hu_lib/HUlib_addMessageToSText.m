function s = HUlib_addMessageToSText(d, s, prefix, msg)
%HULIB_ADDMESSAGETOSTEXT  A new line with a prefix, which may be empty, and a message.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

s = HUlib_addLineToSText(d, s);
t = s.l(s.cl + 1);
for k = 1:numel(prefix)
    t = HUlib_addCharToTextLine(d, t, prefix(k));
end
for k = 1:numel(msg)
    t = HUlib_addCharToTextLine(d, t, msg(k));
end
s.l(s.cl + 1) = t;
end
