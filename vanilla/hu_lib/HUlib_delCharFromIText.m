function it = HUlib_delCharFromIText(d, it)
%HULIB_DELCHARFROMITEXT  Delete a character, keeping to the left margin.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if it.l.len ~= it.lm
    it.l = HUlib_delCharFromTextLine(d, it.l);
end
end
