function done = wipe_ScreenWipe(d, wipeno, x, y, width, height, ticks) %#ok<INUSL>
%WIPE_SCREENWIPE  A piece of a wipe. wipeno 0 is the color transform, never used by the game,
%   and 1 the melt. C makes its copies of the screens column first to go faster, and keeps
%   them so afterwards, but nothing reads them later: here they stay as they are.
% initial stuff

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.wipe_go
    d.wipe_go = true;
    if wipeno == 0
        d.scr0 = d.scr2;
    else
        wipe_initMelt(d, width, height);
    end
end

% do a piece of wipe-in
if wipeno == 0
    rc = wipe_doColorXForm(d, ticks);
else
    rc = wipe_doMelt(d, width, height, ticks);
end

% final stuff
if rc
    d.wipe_go = false;
    d.wipe_y = [];
end

done = ~d.wipe_go;
end

function rc = wipe_doColorXForm(d, ticks)
w = double(d.scr0);
e = double(d.scr3);
changed = any(w(:) ~= e(:));
above = w > e;
below = w < e;
w(above) = max(w(above) - ticks, e(above));
w(below) = min(w(below) + ticks, e(below));
d.scr0 = uint8(w);
rc = ~changed;
end

function wipe_initMelt(d, width, height) %#ok<INUSD>
% copy start screen to main screen
d.scr0 = d.scr2;

% setup initial column positions (y<0 => not ready to scroll yet)
y = zeros(1, width);
y(1) = -mod(M_Random(d), 16);
for i = 2:width
    r = mod(M_Random(d), 3) - 1;
    y(i) = y(i - 1) + r;
    if y(i) > 0
        y(i) = 0;
    elseif y(i) == -16
        y(i) = -15;
    end
end
d.wipe_y = y;
end

function done = wipe_doMelt(d, width, height, ticks)
done = true;
width = fix(width / 2);
y = d.wipe_y;
s0 = d.scr0;
st = d.scr2;
en = d.scr3;
while ticks > 0
    ticks = ticks - 1;
    for i = 1:width
        yi = y(i);
        if yi < 0
            y(i) = yi + 1;
            done = false;
        elseif yi < height
            if yi < 16
                dy = yi + 1;
            else
                dy = 8;
            end
            if yi + dy >= height
                dy = height - yi;
            end
            cols = [2 * i - 1, 2 * i];
            % The end screen comes down to the new y, the start screen moves down below it.
            s0(yi + 1 : yi + dy, cols) = en(yi + 1 : yi + dy, cols);
            yi = yi + dy;
            s0(yi + 1 : height, cols) = st(1 : height - yi, cols);
            y(i) = yi;
            done = false;
        end
    end
end
d.scr0 = s0;
d.wipe_y = y;
end
