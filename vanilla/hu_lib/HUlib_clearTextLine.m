function t = HUlib_clearTextLine(d, t) %#ok<INUSL>
%HULIB_CLEARTEXTLINE  Empty a line of text. t.l holds its character codes, t.len their number.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

t.len = 0;
t.l = [];
t.needsupdate = 1;
end
