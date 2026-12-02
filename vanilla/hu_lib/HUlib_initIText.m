function it = HUlib_initIText(d, x, y, font, startchar, on)
%HULIB_INITITEXT  An input text widget. lm is the left margin, default start of text.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

it = struct('l', HUlib_initTextLine(d, x, y, font, startchar), 'lm', 0, 'on', on, 'laston', true);
end
