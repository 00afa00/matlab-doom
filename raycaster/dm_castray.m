function [dist, tile, side] = dm_castray(map, px, py, rdx, rdy)
%DM_CASTRAY  Scalar DDA ray cast. Returns distance to the first wall.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

[nr, nc] = size(map);
mapX = floor(px); mapY = floor(py);
if rdx == 0, deltaX = 1e30; else, deltaX = abs(1/rdx); end
if rdy == 0, deltaY = 1e30; else, deltaY = abs(1/rdy); end
if rdx < 0, stepX = -1; sideX = (px - mapX)*deltaX; else, stepX = 1; sideX = (mapX + 1 - px)*deltaX; end
if rdy < 0, stepY = -1; sideY = (py - mapY)*deltaY; else, stepY = 1; sideY = (mapY + 1 - py)*deltaY; end
tile = 0; side = 0;
for k = 1:(nr + nc + 2)
    if sideX < sideY
        sideX = sideX + deltaX; mapX = mapX + stepX; side = 0;
    else
        sideY = sideY + deltaY; mapY = mapY + stepY; side = 1;
    end
    if mapX < 0 || mapY < 0 || mapX >= nc || mapY >= nr
        dist = Inf; return;
    end
    tile = map(mapY + 1, mapX + 1);
    if tile > 0, break; end
end
if side == 0, dist = sideX - deltaX; else, dist = sideY - deltaY; end
end
