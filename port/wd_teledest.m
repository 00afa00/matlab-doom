function dest = wd_teledest(L, tag)
%WD_TELEDEST  Where a teleporter line with this tag leads: [x y angle], or [].

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

dest = [];
if tag == 0 || isempty(L.teleX), return; end
inTagged = L.secTag(L.teleSec) == tag;
k = find(inTagged, 1);
if ~isempty(k)
    dest = [L.teleX(k), L.teleY(k), L.teleAng(k)];
end
end
