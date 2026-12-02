function [hits, fromFront] = wd_crossed(L, x0, y0, x1, y1, lines)
%WD_CROSSED  Which of LINES does the step from (x0,y0) to (x1,y1) cross?
%   HITS is a column of line numbers. FROMFRONT says, for each, whether the step
%   started on the line's front side.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

lines = lines(:);
if isempty(lines)
    hits = zeros(0, 1);
    fromFront = false(0, 1);
    return;
end
sideBefore = (x0 - L.lnX1(lines)) .* L.lnDY(lines) - (y0 - L.lnY1(lines)) .* L.lnDX(lines);
sideAfter  = (x1 - L.lnX1(lines)) .* L.lnDY(lines) - (y1 - L.lnY1(lines)) .* L.lnDX(lines);
mx = x1 - x0;
my = y1 - y0;
endA = (L.lnX1(lines) - x0) * my - (L.lnY1(lines) - y0) * mx;
endB = (L.lnX1(lines) + L.lnDX(lines) - x0) * my - (L.lnY1(lines) + L.lnDY(lines) - y0) * mx;
crossed = (sideBefore > 0) ~= (sideAfter > 0) & (endA > 0) ~= (endB > 0);
hits = lines(crossed);
fromFront = sideBefore(crossed) > 0;
end
