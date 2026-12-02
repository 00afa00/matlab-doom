function T = dm_textures()
%DM_TEXTURES  Procedural 64x64 wall / floor / ceiling textures (no image files).
%   T.atlas : 64 x 256 x 3  (brick | stone | tech | hell)
%   T.floor, T.ceil, T.exit : 64 x 64 x 3

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

N = 64;
rng(42, 'twister');
[X, Y] = meshgrid(0:N-1, 0:N-1);

%% 1) Red brick
bh = 16; bw = 32;
row = floor(Y / bh);
xo  = mod(X + mod(row, 2) * bw/2, bw);
yo  = mod(Y, bh);
mortar = xo < 2 | yo < 2;
n = rand(N) * 0.12;
brick = cat(3, 0.58 + n, 0.24 + 0.6*n, 0.18 + 0.4*n);
bid  = floor((X + mod(row, 2) * bw/2) / bw) + row * 4;
bvar = 0.85 + 0.3 * rand(1, max(bid(:)) + 1);
brick = brick .* bvar(bid + 1);
g = 0.40 + rand(N) * 0.08;
brick = paint(brick, mortar, g, g, g);

%% 2) Grey stone blocks
bs = 16;
bx = floor(X / bs); by = floor(Y / bs);
lv = 0.42 + 0.22 * rand(N/bs, N/bs);
st = lv(sub2ind(size(lv), by + 1, bx + 1)) + 0.08 * rand(N) - 0.04;
edge = mod(X, bs) < 1 | mod(Y, bs) < 1;
st(edge) = 0.16;
crack = abs(sin(X/3 + 4*sin(Y/5))) < 0.05 & rand(N) < 0.6;
st(crack) = st(crack) * 0.6;
stone = cat(3, st * 0.85, st * 0.86, st * 0.95);

%% 3) Tech panel (blue-grey metal with lights)
base = 0.32 + 0.04 * rand(N);
seam = mod(Y, 16) == 0 | mod(Y, 16) == 15 | mod(X, 32) == 0 | mod(X, 32) == 31;
base(seam) = 0.13;
tech = cat(3, base * 0.78, base * 0.84, base * 1.0);
lit = Y >= 26 & Y <= 29 & mod(X, 32) >= 6 & mod(X, 32) <= 25;
tech = paint(tech, lit, 0.2, 0.95, 0.35);
riv = (mod(X, 32) == 3 | mod(X, 32) == 28) & (mod(Y, 16) == 3 | mod(Y, 16) == 12);
tech = paint(tech, riv, 0.62, 0.64, 0.7);
vent = Y >= 44 & Y <= 56 & mod(X, 32) >= 8 & mod(X, 32) <= 23 & mod(Y, 2) == 0;
tech = paint(tech, vent, 0.08, 0.08, 0.1);

%% 4) Hell marble
v = 0.5 + 0.5 * sin(X/4.5 + 2.5*sin(Y/6.3) + 1.5*sin((X + Y)/9));
r = 0.30 + 0.32 * v + 0.05 * rand(N);
hell = cat(3, r, 0.06 + 0.05*v, 0.06 + 0.04*v);
vein = abs(sin(Y/3.1 + 3*sin(X/7.7))) < 0.08;
hell = paint(hell, vein, 0.12, 0.02, 0.02);

%% Floor: large green-grey tiles
ts = 32;
tm = mod(X, ts) < 2 | mod(Y, ts) < 2;
f = 0.44 + 0.07 * rand(N);
f(tm) = 0.2;
fl = cat(3, f * 0.72, f * 0.80, f * 0.68);

%% Ceiling: dark brownish panels
cl = 0.27 + 0.04 * rand(N);
ps = mod(X, 16) < 1 | mod(Y, 16) < 1;
cl(ps) = 0.12;
ce = cat(3, cl * 0.9, cl * 0.82, cl * 0.8);

%% Exit pad: glowing green with border and X
e  = 0.12 + 0.08 * rand(N);
ex = cat(3, e * 0.5, e + 0.45, e * 0.5);
glow = X < 3 | Y < 3 | X > 60 | Y > 60 | abs(X - Y) < 2 | abs(X + Y - 63) < 2;
ex = paint(ex, glow, 0.25, 1.0, 0.35);

T.atlas = clamp01(cat(2, brick, stone, tech, hell));
T.floor = clamp01(fl);
T.ceil  = clamp01(ce);
T.exit  = clamp01(ex);
end

function img = paint(img, mask, r, g, b)
%PAINT  Set masked pixels to a colour (scalars or full-size matrices).
cols = {r, g, b};
for c = 1:3
    ch = img(:, :, c);
    v = cols{c};
    if isscalar(v)
        ch(mask) = v;
    else
        ch(mask) = v(mask);
    end
    img(:, :, c) = ch;
end
end

function img = clamp01(img)
img = min(max(img, 0), 1);
end
