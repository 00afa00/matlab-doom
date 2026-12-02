function t = HUlib_initTextLine(d, x, y, f, sc)
%HULIB_INITTEXTLINE  A line of text at x, y. f is the font's lump numbers, sc its first character.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

t = struct('x', x, 'y', y, 'f', f, 'sc', sc, 'l', [], 'len', 0, 'needsupdate', 0);
t = HUlib_clearTextLine(d, t);
end
