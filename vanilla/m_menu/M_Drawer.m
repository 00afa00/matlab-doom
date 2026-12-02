function M_Drawer(d)
%M_DRAWER  Called after the view has been rendered, but before it has been blitted.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.inhelpscreens = false;

% Horiz. & Vertically center string and print it.
if d.messageToPrint
    msg = d.messageString;
    n = numel(msg);
    start = 0;
    y = 100 - fix(M_StringHeight(d, msg) / 2);
    while start < n
        rest = n - start;
        i = 0;
        % C's string has 40 bytes, and quit messages run past them. In the reference program
        % the stack after it has one byte that stays from call to call, found by measuring:
        % a line of 47 bytes goes on with the 48th of an earlier longer line, if there was one.
        buf = zeros(1, 80);
        buf(48) = d.m_stringstale;
        while i < rest
            if msg(start + i + 1) == newline
                buf(1:i) = double(msg(start + 1 : start + i));
                start = start + i + 1;
                break;
            end
            i = i + 1;
        end
        % C compares with the length of what is left NOW, after the step over a line. When that
        % equals the line just taken, the last line replaces it, and it is not drawn. Bug kept.
        if i == n - start
            buf(1:i + 1) = [double(msg(start + 1 : n)), 0];
            start = start + i;
        end
        string = char(buf(1 : find(buf == 0, 1) - 1));
        d.m_stringstale = buf(48);
        x = 160 - fix(M_StringWidth(d, string) / 2);
        M_WriteText(d, x, y, string);
        y = y + d.m_fontheight;
    end
    return;
end

if ~d.menuactive
    return;
end

m = d.menus.(d.currentMenu);
if ~isempty(m.routine)
    m.routine(d);                           % call Draw routine
end

% DRAW MENU
x = m.x;
y = m.y;
for i = 1:m.numitems
    if ~isempty(m.menuitems(i).name)
        V_DrawPatchDirect(d, x, y, 0, m.menuitems(i).name);
    end
    y = y + 16;
end

% DRAW SKULL
skullName = {'M_SKULL1', 'M_SKULL2'};
V_DrawPatchDirect(d, x - 32, m.y - 5 + d.itemOn * 16, 0, skullName{d.whichSkull + 1});
end
