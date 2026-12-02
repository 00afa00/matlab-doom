function s = HUlib_addLineToSText(d, s)
%HULIB_ADDLINETOSTEXT  Move on to a new, clear line.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

s.cl = s.cl + 1;
if s.cl == s.h
    s.cl = 0;
end
s.l(s.cl + 1) = HUlib_clearTextLine(d, s.l(s.cl + 1));

% everything needs updating
for i = 1:s.h
    s.l(i).needsupdate = 4;
end
end
