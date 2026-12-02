function S = dm_sprites()
%DM_SPRITES  Procedural sprites: imp, corpse, ammo clip, medikit, pistol.
%   S.list{k}  : struct with .rgb (64x64x3) and .alpha (64x64 logical)
%                k = 1 imp, 2 corpse, 3 ammo clip, 4 medikit
%   S.gun, S.gunFlash : struct with .rgb and .alpha (double 0..1)

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

N = 64;
rng(3, 'twister');
[X, Y] = meshgrid(0:N-1, 0:N-1);
ell = @(cx, cy, rx, ry) ((X - cx)/rx).^2 + ((Y - cy)/ry).^2 <= 1;

%% 1) Imp
body  = ell(31.5, 40, 11, 15);
head  = ell(31.5, 18, 8.5, 9);
armL  = ell(15, 38, 5, 11);
armR  = ell(48, 38, 5, 11);
legL  = X >= 23 & X <= 29 & Y >= 52 & Y <= 63;
legR  = X >= 34 & X <= 40 & Y >= 52 & Y <= 63;
hornL = Y >= 4 & Y <= 12 & abs(X - (25 - (12 - Y)*0.8)) <= 1.6;
hornR = Y >= 4 & Y <= 12 & abs(X - (38 + (12 - Y)*0.8)) <= 1.6;
shape = body | head | armL | armR | legL | legR | hornL | hornR;
lightv = 0.72 + 0.28 * (1 - ((X - 31.5)/32).^2) + 0.06 * rand(N);
imp = cat(3, 0.55 * lightv, 0.33 * lightv, 0.20 * lightv);
imp = paint(imp, ell(31.5, 42, 6, 9), 0.72 * lightv, 0.50 * lightv, 0.34 * lightv);   % belly
imp = paint(imp, hornL | hornR, 0.85, 0.82, 0.7);
imp = paint(imp, ell(27, 17, 2.2, 1.6) | ell(36, 17, 2.2, 1.6), 1.0, 0.9, 0.15);     % eyes
imp = paint(imp, ell(27, 17, 0.9, 0.9) | ell(36, 17, 0.9, 0.9), 0.9, 0.1, 0.05);     % pupils
imp = paint(imp, Y == 23 & abs(X - 31.5) <= 4, 0.12, 0.03, 0.03);                    % mouth
imp = paint(imp, (Y == 24) & ismember(X, [28 30 33 35]), 0.95, 0.95, 0.9);           % teeth
imp = paint(imp, ell(15, 49, 3, 2) | ell(48, 49, 3, 2), 0.9, 0.9, 0.85);             % claws
imp = paint(imp, outline(shape), 0.10, 0.04, 0.03);
S.list{1} = struct('rgb', clamp01(imp), 'alpha', shape);

%% 2) Corpse
pool  = ell(31.5, 57, 25, 5.5);
bodyD = ell(31.5, 55, 16, 4);
cor = cat(3, 0.45 + 0.1*rand(N), 0.04 + 0.03*rand(N), 0.04 * ones(N));
cor = paint(cor, bodyD, 0.42 * lightv, 0.25 * lightv, 0.15 * lightv);
cor = paint(cor, ell(31.5, 55, 4, 1.5), 1.0, 0.9, 0.15);
cor = paint(cor, outline(pool | bodyD), 0.15, 0.02, 0.02);
S.list{2} = struct('rgb', clamp01(cor), 'alpha', pool | bodyD);

%% 3) Ammo clip
box = X >= 22 & X <= 41 & Y >= 50 & Y <= 62;
am = cat(3, 0.78 + 0.05*rand(N), 0.66 + 0.05*rand(N), 0.22 * ones(N));
am = paint(am, box & Y >= 55 & Y <= 56, 0.25, 0.2, 0.08);
am = paint(am, box & mod(X, 4) == 0 & Y <= 54, 0.95, 0.85, 0.4);
am = paint(am, outline(box), 0.25, 0.2, 0.08);
S.list{3} = struct('rgb', clamp01(am), 'alpha', box);

%% 4) Medikit
box = X >= 21 & X <= 42 & Y >= 47 & Y <= 62;
md = cat(3, 0.9 * ones(N), 0.9 * ones(N), 0.9 * ones(N));
cross = (abs(X - 31.5) <= 2.5 & Y >= 50 & Y <= 59) | (abs(Y - 54.5) <= 2.5 & X >= 26 & X <= 37);
md = paint(md, cross, 0.9, 0.1, 0.1);
md = paint(md, outline(box), 0.3, 0.3, 0.3);
S.list{4} = struct('rgb', clamp01(md), 'alpha', box);

%% Pistol (canvas 110 x 110; rows 0..29 reserved for the muzzle flash)
gw = 110; gh = 110;
[GX, GY] = meshgrid(0:gw-1, 0:gh-1);
Yg = GY - 30;
slide  = GX >= 44 & GX <= 80 & Yg >= 0  & Yg <= 22;
muzzle = GX >= 54 & GX <= 70 & Yg >= -8 & Yg <= 0;
frameP = GX >= 46 & GX <= 78 & Yg >= 22 & Yg <= 34;
grip   = Yg >= 34 & Yg <= 79 & GX >= 52 - (Yg - 34)*0.25 & GX <= 76 - (Yg - 34)*0.25;
gunS   = slide | muzzle | frameP | grip;
hand   = ((GX - 60)/18).^2 + ((Yg - 62)/16).^2 <= 1;
sleeve = Yg >= 72 & abs(GX - 58) <= 24;
thumb  = ((GX - 42)/6).^2 + ((Yg - 46)/9).^2 <= 1;
handS  = (hand | sleeve | thumb) & ~slide & ~muzzle;
gun = zeros(gh, gw, 3);
gun = paint(gun, slide, 0.46, 0.47, 0.50);
gun = paint(gun, slide & GX <= 50, 0.58, 0.59, 0.62);
gun = paint(gun, slide & Yg <= 3, 0.30, 0.31, 0.34);
gun = paint(gun, muzzle, 0.22, 0.22, 0.25);
gun = paint(gun, frameP, 0.36, 0.37, 0.40);
gun = paint(gun, grip, 0.28, 0.18, 0.12);
gun = paint(gun, grip & mod(GX + Yg, 4) == 0, 0.22, 0.14, 0.09);
gun = paint(gun, handS, 0.85, 0.65, 0.50);
gun = paint(gun, sleeve, 0.22, 0.32, 0.18);
gun = paint(gun, thumb, 0.80, 0.60, 0.46);
allS = gunS | handS;
gun = paint(gun, outline(allS), 0.06, 0.05, 0.05);
S.gun = struct('rgb', clamp01(gun), 'alpha', double(allS));

flash = ((GX - 62)/14).^2 + ((Yg + 14)/14).^2 <= 1;
spark = ((GX - 62)/22).^2 + ((Yg + 14)/9).^2 <= 1 & mod(GX + 2*Yg, 3) == 0;
gf = paint(gun, flash | spark, 1.0, 0.75, 0.15);
gf = paint(gf, ((GX - 62)/7).^2 + ((Yg + 14)/7).^2 <= 1, 1.0, 1.0, 0.7);
S.gunFlash = struct('rgb', clamp01(gf), 'alpha', double(allS | flash | spark));
end

function m = outline(shape)
%OUTLINE  One-pixel inner outline of a logical shape (no toolbox needed).
inner = conv2(double(shape), ones(3), 'same') == 9;
m = shape & ~inner;
end

function img = paint(img, mask, r, g, b)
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
