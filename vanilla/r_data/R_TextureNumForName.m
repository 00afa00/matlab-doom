function n = R_TextureNumForName(d, name)
%R_TEXTURENUMFORNAME  A texture's number, as in C. "-" is texture 0, meaning none.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~isempty(name) && name(1) == '-'
    n = 0;
    return;
end
name = upper(name);
assert(isKey(d.texture_index, name), 'R_TextureNumForName:missing', ...
    'R_TextureNumForName: %s not found', name);
n = d.texture_index(name);
end
