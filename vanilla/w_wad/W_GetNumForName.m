function n = W_GetNumForName(d, name)
%W_GETNUMFORNAME  A lump's number. It is an error if the WAD has none of that name.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

n = W_CheckNumForName(d, name);
assert(n > 0, 'W_GetNumForName:missing', 'W_GetNumForName: %s not found!', name);
end
