function FB = wd_automap(L, p, W, H, unitsPerPixel, allMap)
%WD_AUTOMAP  The map screen, as an H-by-W palette image with the player in the middle.
%   Lines appear once the player has seen them. With ALLMAP, from the computer map
%   power-up, the lines not seen yet are shown in grey.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

WALL = 176; TELEPORT = 184; FLOOR_STEP = 64; CEIL_STEP = 231; UNSEEN = 99; PLAYER = 209;
NEVER_SHOWN = 128;

FB = zeros(H, W, 'uint8');
oneSided = L.lnSecB == 0;
hidden = bitand(L.lnFlags, NEVER_SHOWN) > 0;
two = ~oneSided;
floorDiff = false(size(two));
ceilDiff = false(size(two));
floorDiff(two) = L.secFloor(L.lnSecA(two)) ~= L.secFloor(L.lnSecB(two));
ceilDiff(two) = L.secCeil(L.lnSecA(two)) ~= L.secCeil(L.lnSecB(two));

% Later rules win.
color = zeros(size(two));
color(L.lnSeen & ceilDiff) = CEIL_STEP;
color(L.lnSeen & floorDiff) = FLOOR_STEP;
color(L.lnSeen & (oneSided | L.lnSecret)) = WALL;
color(L.lnSeen & L.info.isTeleport(L.lnSpecial + 1)) = TELEPORT;
if allMap, color(~L.lnSeen) = UNSEEN; end
color(hidden) = 0;

ids = find(color > 0);
x1 = (L.lnX1(ids) - p.x) / unitsPerPixel + W / 2;
y1 = H / 2 - (L.lnY1(ids) - p.y) / unitsPerPixel;
x2 = x1 + L.lnDX(ids) / unitsPerPixel;
y2 = y1 - L.lnDY(ids) / unitsPerPixel;
FB = drawLines(FB, x1, y1, x2, y2, color(ids));

% The player, as an arrow pointing the way they face.
shape = [ 9  0; -8  0; 9  0; 3  4; 9  0; 3 -4; -8  0; -11 4; -8  0; -11 -4];
c = cos(p.ang); s = sin(p.ang);
ax = (shape(:, 1) * c - shape(:, 2) * s) + W / 2;
ay = H / 2 - (shape(:, 1) * s + shape(:, 2) * c);
FB = drawLines(FB, ax(1:2:end), ay(1:2:end), ax(2:2:end), ay(2:2:end), PLAYER * ones(5, 1));
end

function FB = drawLines(FB, x1, y1, x2, y2, color)
[H, W] = size(FB);
outside = max(x1, x2) < 1 | min(x1, x2) > W | max(y1, y2) < 1 | min(y1, y2) > H;
x1 = x1(~outside); y1 = y1(~outside); x2 = x2(~outside); y2 = y2(~outside);
color = color(~outside);
if isempty(x1), return; end
steps = max(1, ceil(max(abs(x2 - x1), abs(y2 - y1))));
line = repelem((1:numel(x1))', steps + 1);
ends = cumsum(steps + 1);
k = (1:ends(end))' - (ends(line) - steps(line) - 1);
t = (k - 1) ./ steps(line);
col = round(x1(line) + t .* (x2(line) - x1(line)));
row = round(y1(line) + t .* (y2(line) - y1(line)));
on = col >= 1 & col <= W & row >= 1 & row <= H;
FB((col(on) - 1) * H + row(on)) = uint8(color(line(on)));
end
