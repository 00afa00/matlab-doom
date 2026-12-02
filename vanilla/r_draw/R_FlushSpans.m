function R_FlushSpans(d)
%R_FLUSHSPANS  R_DrawSpan and R_DrawSpanLow, for all the spans waiting in the queue.
%   Each C loop writes  colormap[source[((yfrac >> 10) & 4032) + ((xfrac >> 16) & 63)]]  from
%   left to right, with xfrac and yfrac going up by their steps. Bits 16 to 21 of those are the
%   same whether a 32-bit sum wraps or not, and a double holds these sums exactly.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

n = d.span_n;
if n == 0, return; end
d.span_n = 0;
count = d.span_count(1:n);
ends = cumsum(count);
total = ends(n);
si = zeros(total, 1);
si(ends(1:n - 1) + 1) = 1;
si(1) = 1;
si = cumsum(si);
k = (0 : total - 1)' - (ends(si) - count(si));
xf = floor((d.span_xfrac(si) + k .* d.span_xstep(si)) / 65536);
yf = floor((d.span_yfrac(si) + k .* d.span_ystep(si)) / 65536);
spot = (yf - 64 * floor(yf / 64)) * 64 + (xf - 64 * floor(xf / 64));
pixel = d.colormaps(d.span_cmap(si) + double(d.rpool(d.span_src(si) + spot + 1)) + 1);
y = d.span_y(si) + d.viewwindowy;
if d.detailshift
    % Each spot goes to two pixels, one after the other in memory. C counts count + 1 spots
    % over doubled x, so a span can run on to the next row. x here is memory order.
    lin = y * 320 + d.span_x(si) + 2 * k;
    lin = [lin; lin + 1];
    pixel = [pixel; pixel];
    keep = lin < 64000;
    ord = reshape(1 : numel(lin), [], 2)';
    ord = ord(:);
    lin = lin(ord);
    pixel = pixel(ord);
    keep = keep(ord);
    lin = lin(keep);
    pixel = pixel(keep);
    row = floor(lin / 320);
    d.scr0((lin - row * 320) * 200 + row + 1) = pixel;
else
    d.scr0(d.span_x(si) * 200 + y + k * 200 + 1) = pixel;
end
end
