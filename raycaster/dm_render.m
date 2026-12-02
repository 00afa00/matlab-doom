function F = dm_render(g, lvl, T, S, W, H, FOV)
%DM_RENDER  Raycast one frame. Returns an H-by-W-by-3 double image in [0,1].
%   Fully vectorised: walls (DDA over all columns at once), textured floor and
%   ceiling, depth-sorted billboard sprites with a z-buffer, weapon, HUD bits.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

map = lvl.map;
[nr, nc] = size(map);
px = g.px; py = g.py;
dirX = cos(g.ang); dirY = sin(g.ang);
pl = tan(FOV/2);
planeX = -dirY * pl; planeY = dirX * pl;
camX = (2*(0:W-1) + 1)/W - 1;             % pixel centres, -1..1
rdx = dirX + planeX * camX;
rdy = dirY + planeY * camX;
shade = @(d) max(0.06, min(1, 2.4 ./ (0.9 + d)));
half = H/2;

%% ---- Walls: vectorised DDA over every screen column ----
mapX = floor(px) * ones(1, W);
mapY = floor(py) * ones(1, W);
deltaX = abs(1 ./ rdx); deltaX(~isfinite(deltaX)) = 1e30;
deltaY = abs(1 ./ rdy); deltaY(~isfinite(deltaY)) = 1e30;
stepX = ones(1, W); stepX(rdx < 0) = -1;
stepY = ones(1, W); stepY(rdy < 0) = -1;
sideX = (mapX + 1 - px) .* deltaX; neg = rdx < 0; sideX(neg) = (px - mapX(neg)) .* deltaX(neg);
sideY = (mapY + 1 - py) .* deltaY; neg = rdy < 0; sideY(neg) = (py - mapY(neg)) .* deltaY(neg);
hit  = false(1, W);
side = false(1, W);
tile = ones(1, W);
for k = 1:(nr + nc + 2)
    act = ~hit;
    if ~any(act), break; end
    gx = act & (sideX < sideY);
    gy = act & ~gx;
    sideX(gx) = sideX(gx) + deltaX(gx); mapX(gx) = mapX(gx) + stepX(gx); side(gx) = false;
    sideY(gy) = sideY(gy) + deltaY(gy); mapY(gy) = mapY(gy) + stepY(gy); side(gy) = true;
    cx = min(max(mapX, 0), nc - 1);
    cy = min(max(mapY, 0), nr - 1);
    t  = map(cx * nr + cy + 1);
    nh = act & (t > 0);
    tile(nh) = t(nh);
    hit = hit | nh;
end
perp = sideY - deltaY;
perp(~side) = sideX(~side) - deltaX(~side);
perp = max(perp, 1e-3);

wallX = py + perp .* rdy;
wallX(side) = px + perp(side) .* rdx(side);
wallX = wallX - floor(wallX);
texX = floor(wallX * 64);
flip = (~side & rdx > 0) | (side & rdy < 0);
texX(flip) = 63 - texX(flip);
texX = min(max(texX, 0), 63);

lineH = H ./ perp;
R = (1:H)';
rel = (R - half) ./ lineH + 0.5;            % H x W
wallMask = rel >= 0 & rel < 1;
texY = min(63, max(0, floor(rel * 64)));
acol = (tile - 1) * 64 + texX;              % 0-based atlas column (1 x W)
aidx = acol * 64 + texY + 1;                % linear index into 64x256 atlas (H x W)
shW = shade(perp);
shW(side) = shW(side) * 0.72;

%% ---- Floor and ceiling casting ----
p = (1:half)';
rowDist = half ./ p;                        % half x 1
FX = px + rowDist .* rdx;                   % half x W
FY = py + rowDist .* rdy;
cX = floor(FX); cY = floor(FY);
fidx = floor((FX - cX) * 64) * 64 + floor((FY - cY) * 64) + 1;
cXc = min(max(cX, 0), nc - 1);
cYc = min(max(cY, 0), nr - 1);
isExit = lvl.exit(cXc * nr + cYc + 1);
shF = shade(rowDist);
floorRows = half+1:H;
ceilRows  = half:-1:1;

F = zeros(H, W, 3);
for c = 1:3
    ft = T.floor(:, :, c); et = T.exit(:, :, c); ct = T.ceil(:, :, c);
    fv = ft(fidx);
    fv(isExit) = et(fidx(isExit));
    F(floorRows, :, c) = fv .* shF;
    F(ceilRows, :, c)  = ct(fidx) .* shF;
    A  = T.atlas(:, :, c);
    wv = A(aidx) .* shW;
    Fc = F(:, :, c);
    Fc(wallMask) = wv(wallMask);
    F(:, :, c) = Fc;
end

%% ---- Sprites (far to near, z-buffered against walls) ----
ents = g.ents;
if ~isempty(ents)
    d2 = ([ents.x] - px).^2 + ([ents.y] - py).^2;
    [~, order] = sort(d2, 'descend');
    invDet = 1 / (planeX * dirY - dirX * planeY);
    for k = order
        e = ents(k);
        if e.kind == 0, continue; end
        sp = S.list{e.kind};
        dx = e.x - px; dy = e.y - py;
        tX = invDet * (dirY * dx - dirX * dy);
        tY = invDet * (-planeY * dx + planeX * dy);
        if tY <= 0.1, continue; end
        sx = (W/2) * (1 + tX / tY);
        sh = abs(round(H / tY)); sw = sh;
        if sh < 1, continue; end
        y0 = round(half - sh/2); x0 = round(sx - sw/2);
        cols = max(1, x0):min(W, x0 + sw - 1);
        rows = max(1, y0):min(H, y0 + sh - 1);
        if isempty(cols) || isempty(rows), continue; end
        tx = min(63, floor((cols - x0) / sw * 64));
        ty = min(63, floor((rows - y0) / sh * 64));
        idx = tx * 64 + ty' + 1;                      % rows x cols
        m = sp.alpha(idx) & (perp(cols) > tY);
        if ~any(m(:)), continue; end
        s  = shade(tY);
        hf = e.flash;
        for c = 1:3
            src = sp.rgb(:, :, c);
            v = src(idx) * s;
            v = v * (1 - hf) + hf;
            blk = F(rows, cols, c);
            blk(m) = v(m);
            F(rows, cols, c) = blk;
        end
    end
end

%% ---- Weapon ----
if g.alive
    if g.flash > 0, gun = S.gunFlash; else, gun = S.gun; end
    [gh, gw] = size(gun.alpha);
    bobX = round(5 * sin(g.bob));
    bobY = round(3 * abs(cos(g.bob)));
    x0 = round(W/2 - gw/2) + 14 + bobX;
    y0 = H - gh + 1 + 12 + round(g.recoil) + bobY;
    F = blit(F, gun.rgb, gun.alpha, x0, y0);
end

%% ---- Crosshair ----
cxp = round(W/2); cyp = round(half);
F([cyp-4, cyp-3, cyp+3, cyp+4], cxp, :) = 0.95;
F(cyp, [cxp-4, cxp-3, cxp+3, cxp+4], :) = 0.95;

%% ---- Damage flash / death tint ----
a = min(0.55, g.dmg);
if ~g.alive, a = 0.6; end
if a > 0
    F(:, :, 1) = F(:, :, 1) * (1 - a) + a * 0.9;
    F(:, :, 2) = F(:, :, 2) * (1 - a);
    F(:, :, 3) = F(:, :, 3) * (1 - a);
end

%% ---- Minimap (top-right) ----
sc = 2;
mm = 0.1 * ones(nr, nc);
mm(map > 0) = 0.55;
mmc = repmat(mm, 1, 1, 3);
mmc(:, :, 2) = mmc(:, :, 2) + 0.5 * lvl.exit;
mmS = zeros(nr * sc, nc * sc, 3);
for c = 1:3, mmS(:, :, c) = kron(mmc(:, :, c), ones(sc)); end
for k = 1:numel(ents)
    if ents(k).kind == 1
        mmS = dot(mmS, ents(k).x, ents(k).y, sc, [1 0.15 0.1]);
    end
end
mmS = dot(mmS, px, py, sc, [1 1 0.2]);
F = blit(F, mmS, 0.8 * ones(size(mm) * sc), W - nc * sc - 3, 4);

F = min(max(F, 0), 1);
end

function F = blit(F, img, alpha, x0, y0)
%BLIT  Alpha-blend IMG onto F with its top-left corner at (x0, y0), clipped.
[h, w, ~] = size(img);
[H, W, ~] = size(F);
r1 = max(1, y0); r2 = min(H, y0 + h - 1);
c1 = max(1, x0); c2 = min(W, x0 + w - 1);
if r1 > r2 || c1 > c2, return; end
sr = (r1:r2) - y0 + 1;
sc = (c1:c2) - x0 + 1;
a = alpha(sr, sc);
for c = 1:3
    F(r1:r2, c1:c2, c) = F(r1:r2, c1:c2, c) .* (1 - a) + img(sr, sc, c) .* a;
end
end

function img = dot(img, x, y, sc, rgb)
%DOT  Paint a sc-by-sc dot on the minimap at world position (x, y).
[h, w, ~] = size(img);
r = min(h, max(1, floor(y * sc) + 1)); c = min(w, max(1, floor(x * sc) + 1));
r2 = min(h, r + sc - 1); c2 = min(w, c + sc - 1);
for k = 1:3, img(r:r2, c:c2, k) = rgb(k); end
end
