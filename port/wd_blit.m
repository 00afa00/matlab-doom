function FB = wd_blit(FB, pics, name, x0, y0)
%WD_BLIT  Draw a named picture on a screen image, using the picture's own offsets.
%   A picture the WAD does not have is skipped.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~isKey(pics, name), return; end
c = pics(name);
x = x0 - c.lo;
y = y0 - c.to;
[h, w] = size(c.img);
r1 = max(1, y + 1); r2 = min(size(FB, 1), y + h);
c1 = max(1, x + 1); c2 = min(size(FB, 2), x + w);
if r1 > r2 || c1 > c2, return; end
rows = (r1:r2) - y; cols = (c1:c2) - x;
mask = c.mask(rows, cols);
img = c.img(rows, cols);
region = FB(r1:r2, c1:c2);
region(mask) = img(mask);
FB(r1:r2, c1:c2) = region;
end
