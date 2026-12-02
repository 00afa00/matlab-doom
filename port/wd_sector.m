function sec = wd_sector(L, x, y)
%WD_SECTOR  Sector containing point (x, y), found by descending the BSP tree.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

n = numel(L.ndX);
while n > 0
    if (x - L.ndX(n)) * L.ndDY(n) - (y - L.ndY(n)) * L.ndDX(n) > 0
        n = L.ndChild(n, 1);
    else
        n = L.ndChild(n, 2);
    end
end
sec = L.ssSector(-n);
end
