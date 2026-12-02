function [t, deleted] = HUlib_delCharFromTextLine(d, t) %#ok<INUSL>
%HULIB_DELCHARFROMTEXTLINE  Remove the last character, if there is one.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if t.len == 0
    deleted = false;
else
    t.l = t.l(1:t.len - 1);
    t.len = t.len - 1;
    t.needsupdate = 4;
    deleted = true;
end
end
