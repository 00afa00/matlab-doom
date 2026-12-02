function R_DrawFuzzColumn(d, dc_x, dc_yl, dc_yh)
%R_DRAWFUZZCOLUMN  Spectre/Invisibility. Each pixel becomes colormap 6 of the pixel above or
%   below it, in order, so a pixel can read the one just written. This loop stays per pixel.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

R_FlushColumns(d);

% Adjust borders. Low...
if dc_yl == 0
    dc_yl = 1;
end

% .. and high.
if dc_yh == d.viewheight - 1
    dc_yh = d.viewheight - 2;
end

count = dc_yh - dc_yl;

% Zero length.
if count < 0
    return;
end

if dc_x >= 320 || dc_yl < 0 || dc_yh >= 200
    error('doom:R_DrawFuzzColumn', 'R_DrawFuzzColumn: %d to %d at %d', dc_yl, dc_yh, dc_x);
end

% Does not work with blocky mode, as in C.
c = d.columnofs(dc_x + 1) + 1;
column = double(d.scr0(:, c));
colormaps = d.colormaps;
fuzzoffset = d.fuzzoffset;
fuzzpos = d.fuzzpos;
first = dc_yl + d.viewwindowy + 1;
last = first + count;
if d.track_ub
    % For vd_framecompare: a pixel made from one that came from zone memory is the same case.
    base = (c - 1) * 200;
    pos = fuzzpos;
    for y = first:last
        if any(d.ub_ind == base + y + fuzzoffset(pos + 1) / 320)
            d.ub_ind(end + 1) = base + y;
        end
        pos = mod(pos + 1, 50);
    end
end
for y = first:last
    % Colormap 6 of the pixel one row up or down: FUZZOFF is SCREENWIDTH.
    column(y) = colormaps(1536 + column(y + fuzzoffset(fuzzpos + 1) / 320) + 1);
    % Clamp table lookup index.
    fuzzpos = fuzzpos + 1;
    if fuzzpos == 50
        fuzzpos = 0;
    end
end
d.fuzzpos = fuzzpos;
d.scr0(first:last, c) = column(first:last);
end
