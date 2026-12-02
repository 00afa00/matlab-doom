function L = wd_linegeom(L)
%WD_LINEGEOM  Refresh per-line collision heights after sectors have moved.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

fA = L.secFloor(L.lnSecA);
cA = L.secCeil(L.lnSecA);
two = L.lnSecB > 0;
fB = fA; cB = cA;
fB(two) = L.secFloor(L.lnSecB(two));
cB(two) = L.secCeil(L.lnSecB(two));
L.lnMaxFloor = max(fA, fB);
L.lnMinFloor = min(fA, fB);
L.lnGap = min(cA, cB) - L.lnMaxFloor;
end
