function n = STlib_drawNum(d, n, refresh) %#ok<INUSD>
%STLIB_DRAWNUM  A fairly efficient way to draw a number, based on differences from the old number.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

numdigits = n.width;
num = n.num(d);
w = n.w;
h = n.h;

n.oldnum = num;

neg = num < 0;

if neg
    if numdigits == 2 && num < -9
        num = -9;
    elseif numdigits == 3 && num < -99
        num = -99;
    end
    num = -num;
end

% clear the area
x = n.x - numdigits * w;

if n.y - 168 < 0
    error('doom:drawNum', 'drawNum: n->y - ST_Y < 0');
end

V_CopyRect(d, x, n.y - 168, 4, w * numdigits, h, x, n.y, 0);

% if non-number, do not draw it
if num == 1994
    return;
end

x = n.x;

% in the special case of 0, you draw 0
if num == 0
    V_DrawPatch(d, x - w, n.y, 0, n.p(1));
end

% draw the new number
while num ~= 0 && numdigits ~= 0
    numdigits = numdigits - 1;
    x = x - w;
    V_DrawPatch(d, x, n.y, 0, n.p(rem(num, 10) + 1));
    num = fix(num / 10);
end

% draw a minus sign if necessary
if neg
    V_DrawPatch(d, x - 8, n.y, 0, d.sttminus);
end
end
