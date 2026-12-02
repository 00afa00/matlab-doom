function n = W_CheckNumForName(d, name)
%W_CHECKNUMFORNAME  A lump's number, or -1 if the WAD has none of that name.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

name = upper(name);
if isKey(d.lump_index, name)
    n = d.lump_index(name);
else
    n = -1;
end
end
