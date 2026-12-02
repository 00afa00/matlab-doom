function R_DrawTranslatedColumn(d, dc_x, dc_yl, dc_yh, dc_texturemid, dc_iscale, dc_source, dc_colormap, dc_translation)
%R_DRAWTRANSLATEDCOLUMN  A column with the green colorramp mapped to others, used for players.
%   Note there is no &127 on the source index here, as in C. No doubling in low detail either.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

R_FlushColumns(d);
count = dc_yh - dc_yl;
if count < 0
    return;
end
if dc_x >= 320 || dc_yl < 0 || dc_yh >= 200
    error('doom:R_DrawColumn', 'R_DrawColumn: %d to %d at %d', dc_yl, dc_yh, dc_x);
end
k = (0:count)';
frac = dc_texturemid + (dc_yl - d.centery) * dc_iscale + k * dc_iscale;
frac = mod(frac + 2147483648, 4294967296) - 2147483648;
src = double(d.rpool(dc_source + floor(frac / 65536) + 1));
pixel = d.colormaps(dc_colormap + double(d.translationtables(dc_translation + src + 1)) + 1);
d.scr0(dc_yl + d.viewwindowy + 1 + k, d.columnofs(dc_x + 1) + 1) = pixel;
end
