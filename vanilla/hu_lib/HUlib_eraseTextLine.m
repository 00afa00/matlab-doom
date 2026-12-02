function l = HUlib_eraseTextLine(d, l)
%HULIB_ERASETEXTLINE  Sorta called by HU_Erase and just better darn get things straight.
%   Only erases when NOT in automap and the screen is reduced, and the text must either need
%   updating or refreshing (because of a recent change back from the automap).

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.automapactive && d.viewwindowx ~= 0 && l.needsupdate ~= 0
    lh = d.hu_fontheight + 1;
    yoffset = l.y * 320;
    for y = l.y:l.y + lh - 1
        if y < d.viewwindowy || y >= d.viewwindowy + d.viewheight
            R_VideoErase(d, yoffset, 320);      % erase entire line
        else
            R_VideoErase(d, yoffset, d.viewwindowx);    % erase left border
            R_VideoErase(d, yoffset + d.viewwindowx + d.viewwidth, d.viewwindowx);
            % erase right border
        end
        yoffset = yoffset + 320;
    end
end

d.hulib_lastautomapactive = d.automapactive;
if l.needsupdate ~= 0
    l.needsupdate = l.needsupdate - 1;
end
end
