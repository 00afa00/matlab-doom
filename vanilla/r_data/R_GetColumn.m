function pos = R_GetColumn(d, tex, col)
%R_GETCOLUMN  Where a texture column's bytes start: an offset in d.rpool, 0-based.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

w = d.texturewidthmask(tex + 1) + 1;
col = col - w * floor(col / w);
c = d.texturecolpos{tex + 1};
pos = c(col + 1);
end
