function [img, mask, lo, to] = wd_decodepatch(d)
%WD_DECODEPATCH  Decode a picture lump, stored in the WAD as columns of posts.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

w  = double(typecast(d(1:2), 'int16'));
h  = double(typecast(d(3:4), 'int16'));
lo = double(typecast(d(5:6), 'int16'));
to = double(typecast(d(7:8), 'int16'));
cols = double(typecast(d(9 : 8 + 4*w), 'uint32'));
img = zeros(h, w, 'uint8');
mask = false(h, w);
for c = 1:w
    p = cols(c) + 1;
    while d(p) ~= 255
        topRow = double(d(p));
        len = double(d(p + 1));
        n = min(len, h - topRow);
        if n > 0
            img(topRow + (1:n), c) = d(p + 2 + (1:n));
            mask(topRow + (1:n), c) = true;
        end
        p = p + len + 4;
    end
end
end
