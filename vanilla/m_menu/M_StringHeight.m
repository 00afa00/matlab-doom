function h = M_StringHeight(d, string)
%M_STRINGHEIGHT  Find string height from hu_font chars.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

h = d.m_fontheight * (1 + sum(string == newline));
end
