function FB = wd_hud(view, L, p, keys, showWeapon)
%WD_HUD  Add the weapon to the 3D view and build the full 320x200 screen.
%   VIEW is the 168-row rendered image; the status bar fills the other 32 rows.
%   SHOWWEAPON is false on the map screen.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if nargin < 5, showWeapon = true; end
FB = zeros(200, 320, 'uint8');
FB(1:168, :) = view;
wp = L.info.weap(p.w);
if showWeapon, FB = addWeapon(FB, L, p, wp); end
%% Status bar.
FB = wd_blit(FB, L.pics, 'STBAR', 0, 168);
FB = wd_blit(FB, L.pics, 'STARMS', 104, 168);
if wp.ammo > 0
    FB = bigNumber(FB, L, p.ammo(wp.ammo), 44, 171);
end
FB = bigNumber(FB, L, p.hp, 90, 171);
FB = wd_blit(FB, L.pics, 'STTPRCNT', 90, 171);
FB = bigNumber(FB, L, p.armor, 221, 171);
FB = wd_blit(FB, L.pics, 'STTPRCNT', 221, 171);

% Weapon slots 2..7 light up when owned.
slotX = [111 123 135 111 123 135];
slotY = [172 172 172 182 182 182];
for k = 1:6
    owned = any(p.owned(L.info.slotOrder{k + 1}));
    if owned, base = 'STYSNUM'; else, base = 'STGNUM'; end
    FB = wd_blit(FB, L.pics, sprintf('%s%d', base, k + 1), slotX(k), slotY(k));
end

% Ammo table on the right.
rows = [173 179 185 191];
order = [1 2 3 4];                  % bullets, shells, rockets, cells
for k = 1:4
    FB = smallNumber(FB, L, p.ammo(order(k)), 288, rows(k));
    FB = smallNumber(FB, L, p.maxAmmo(order(k)), 314, rows(k));
end

% Keys, top to bottom.
keyY = [171 181 191];
for k = 1:3
    if keys(k), FB = wd_blit(FB, L.pics, sprintf('STKEYS%d', k - 1), 239, keyY(k)); end
end

% Face follows health.
if p.dead
    FB = wd_blit(FB, L.pics, 'STFDEAD0', 143, 168);
else
    tier = 4 - min(4, floor(p.hp / 20));
    FB = wd_blit(FB, L.pics, sprintf('STFST%d1', tier), 143, 168);
end
end

%% ===================== local helpers =====================
function FB = addWeapon(FB, L, p, wp)
% Offsets stored in the picture place it on the 320x200 screen.
bobX = round(p.bobAmt * cos(p.bobPhase));
bobY = round(p.bobAmt * abs(sin(p.bobPhase)));
sec = wd_sector(L, p.x, p.y);
startmap = (15 - floor(L.secLight(sec) / 16)) * 4;
cm = max(0, min(31, startmap - 23));
if p.flashIdx > 0, cm = 0; end
gunName = sprintf('%s%c0', wp.gun, p.wFrame);
FB = drawWeapon(FB, L, gunName, bobX + 1, p.sy + bobY - 16, cm);
if p.flashIdx > 0 && p.flashIdx <= numel(wp.flashF)
    FB = drawWeapon(FB, L, sprintf('%s%c0', wp.flash, wp.flashF(p.flashIdx)), bobX + 1, p.sy + bobY - 16, 0);
end
end

function FB = drawWeapon(FB, L, name, sx, sy, cm)
if ~isKey(L.pics, name), return; end
c = L.pics(name);
% Weapon offsets are measured from the top-left of the 320x200 screen.
x = sx - c.lo;
y = sy - c.to;
[h, w] = size(c.img);
r1 = max(1, y + 1); r2 = min(168, y + h);
c1 = max(1, x + 1); c2 = min(320, x + w);
if r1 > r2 || c1 > c2, return; end
rows = (r1:r2) - y; cols = (c1:c2) - x;
img = c.img(rows, cols);
mask = c.mask(rows, cols);
region = FB(r1:r2, c1:c2);
region(mask) = L.CM(double(img(mask)) + 1 + 256 * cm);
FB(r1:r2, c1:c2) = region;
end

function FB = bigNumber(FB, L, value, xRight, y)
FB = number(FB, L, value, xRight, y, 'STTNUM', 14);
end

function FB = smallNumber(FB, L, value, xRight, y)
FB = number(FB, L, value, xRight, y, 'STYSNUM', 4);
end

function FB = number(FB, L, value, xRight, y, base, width)
value = max(0, round(value));
digits = sprintf('%d', value);
x = xRight;
for k = numel(digits):-1:1
    x = x - width;
    FB = wd_blit(FB, L.pics, sprintf('%s%c', base, digits(k)), x, y);
end
end
