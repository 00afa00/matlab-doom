function [FB, finished] = wd_intermission(tally, pics)
%WD_INTERMISSION  The screen between levels, as a 320x200 image.
%   TALLY has map, next ('' if none), kills, totalKills, items, totalItems, secrets,
%   totalSecrets, time and par (seconds, NaN for no par), stage and t.
%   Stage 1 counts up the results, with t the tics since it began. Stage 2 names the
%   next level. FINISHED is true when the counting has reached the real values.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

FB = zeros(200, 320, 'uint8');
FB = wd_blit(FB, pics, background(tally.map), 0, 0);

if tally.stage == 2
    FB = centred(FB, pics, 'WIENTER', 2);
    [FB, ~] = levelName(FB, pics, tally.next, 2 + pictureHeight(pics, 'WIENTER') * 5 / 4);
    finished = true;
    return;
end

[FB, nameH] = levelName(FB, pics, tally.map, 2);
FB = centred(FB, pics, 'WIF', 2 + nameH * 5 / 4);

percents = [percent(tally.kills, tally.totalKills), ...
    percent(tally.items, tally.totalItems), percent(tally.secrets, tally.totalSecrets)];
shown = min(percents, floor(tally.t * 2));
labels = {'WIOSTK', 'WIOSTI', 'WIOSTS'};
rowH = round(pictureHeight(pics, 'WINUM0') * 3 / 2);
for k = 1:3
    y = 50 + (k - 1) * rowH;
    FB = wd_blit(FB, pics, labels{k}, 50, y);
    FB = wd_blit(FB, pics, 'WIPCNT', 270, y);
    FB = number(FB, pics, shown(k), 270, y);
end

timeShown = min(tally.time, floor(tally.t * 3));
FB = wd_blit(FB, pics, 'WITIME', 16, 168);
FB = clock(FB, pics, timeShown, 144, 168);
if ~isnan(tally.par)
    FB = wd_blit(FB, pics, 'WIPAR', 176, 168);
    FB = clock(FB, pics, min(tally.par, floor(tally.t * 3)), 304, 168);
end
finished = isequal(shown, percents) && timeShown == tally.time ...
    && (isnan(tally.par) || tally.t * 3 >= tally.par);
end

function name = background(map)
name = 'INTERPIC';                          % the fourth episode and Doom 2 use this one
if map(1) == 'E' && map(2) <= '3'
    name = sprintf('WIMAP%d', map(2) - '1');
end
end

function [FB, h] = levelName(FB, pics, map, y)
if map(1) == 'E'
    name = sprintf('WILV%d%d', map(2) - '1', map(4) - '1');
else
    name = sprintf('CWILV%02d', str2double(map(4:5)) - 1);
end
FB = centred(FB, pics, name, y);
h = pictureHeight(pics, name);
end

function FB = centred(FB, pics, name, y)
if ~isKey(pics, name), return; end
c = pics(name);
FB = wd_blit(FB, pics, name, floor((320 - size(c.img, 2)) / 2) + c.lo, round(y) + c.to);
end

function h = pictureHeight(pics, name)
h = 0;
if isKey(pics, name)
    c = pics(name);
    h = size(c.img, 1);
end
end

function v = percent(count, total)
if total == 0
    v = 100;
else
    v = floor(100 * count / total);
end
end

function FB = number(FB, pics, value, xRight, y)
% Draws to the left of xRight. Returns the image only; see clock for the position.
digits = sprintf('%d', max(0, value));
c = pics('WINUM0');
w = size(c.img, 2);
for k = numel(digits):-1:1
    xRight = xRight - w;
    FB = wd_blit(FB, pics, sprintf('WINUM%c', digits(k)), xRight, y);
end
end

function FB = clock(FB, pics, seconds, xRight, y)
minutes = floor(seconds / 60);
rest = seconds - minutes * 60;
c = pics('WINUM0');
w = size(c.img, 2);
FB = wd_blit(FB, pics, sprintf('WINUM%d', mod(rest, 10)), xRight - w, y);
FB = wd_blit(FB, pics, sprintf('WINUM%d', floor(rest / 10)), xRight - 2 * w, y);
colon = pics('WICOLON');
x = xRight - 2 * w - size(colon.img, 2);
FB = wd_blit(FB, pics, 'WICOLON', x, y);
FB = number(FB, pics, minutes, x, y);
end
