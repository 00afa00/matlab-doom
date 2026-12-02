function it = HUlib_eraseLineFromIText(d, it)
%HULIB_ERASELINEFROMITEXT  Delete all characters after the left margin.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

while it.lm ~= it.l.len
    it.l = HUlib_delCharFromTextLine(d, it.l);
end
end
