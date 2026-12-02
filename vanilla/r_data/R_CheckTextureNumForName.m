function n = R_CheckTextureNumForName(d, name)
%R_CHECKTEXTURENUMFORNAME  A texture's number, or -1 if there is none of that name.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~isempty(name) && name(1) == '-'
    n = 0;
    return;
end
name = upper(name);
if isKey(d.texture_index, name)
    n = d.texture_index(name);
else
    n = -1;
end
end
