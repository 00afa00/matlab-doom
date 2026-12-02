function R_FlushColumns(d)
%R_FLUSHCOLUMNS  R_DrawColumn and R_DrawColumnLow, for all the columns waiting in the queue.
%   Each C loop writes  colormap[source[(frac >> 16) & 127]]  from yl to yh, with frac going up
%   by iscale. The queue holds each column's first frac. Bits 16 to 22 of frac are the same
%   whether a 32-bit sum wraps or not, and a double holds these sums exactly. If two columns
%   write one pixel, the later one is later in ind, and that value stays.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

n = d.col_n;
if n == 0, return; end
d.col_n = 0;
yl = d.col_yl(1:n);
count = d.col_yh(1:n) - yl + 1;
ends = cumsum(count);
total = ends(n);
ci = zeros(total, 1);
ci(ends(1:n - 1) + 1) = 1;
ci(1) = 1;
ci = cumsum(ci);
k = (0 : total - 1)' - (ends(ci) - count(ci));
row = floor((d.col_frac(ci) + k .* d.col_iscale(ci)) / 65536);
row = row - 128 * floor(row / 128);
pixel = d.colormaps(d.col_cmap(ci) + double(d.rpool(d.col_src(ci) + row + 1)) + 1);
y = yl(ci) + d.viewwindowy + k + 1;
if d.track_ub
    % For vd_framecompare: pixels whose byte in C comes from zone memory past the lump.
    past = d.rpool_pad(d.col_src(ci) + row + 1);
    if any(past)
        d.ub_ind = [d.ub_ind; d.col_x(ci(past)) * 200 + y(past)];
    end
end
d.scr0(d.col_x(ci) * 200 + y) = pixel;
if d.detailshift
    d.scr0(d.col_x2(ci) * 200 + y) = pixel;
end
end
