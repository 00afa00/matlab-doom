function AM_changeWindowLoc(d)
%AM_CHANGEWINDOWLOC  Pan the window, and keep its middle on the map.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.m_paninc_x ~= 0 || d.m_paninc_y ~= 0
    d.followplayer = 0;
    d.f_oldloc_x = d.E.MAXINT;
end

d.m_x = wrap32(d.m_x + d.m_paninc_x);
d.m_y = wrap32(d.m_y + d.m_paninc_y);

hw = fix(d.m_w / 2);
hh = fix(d.m_h / 2);

if wrap32(d.m_x + hw) > d.max_x
    d.m_x = wrap32(d.max_x - hw);
elseif wrap32(d.m_x + hw) < d.min_x
    d.m_x = wrap32(d.min_x - hw);
end

if wrap32(d.m_y + hh) > d.max_y
    d.m_y = wrap32(d.max_y - hh);
elseif wrap32(d.m_y + hh) < d.min_y
    d.m_y = wrap32(d.min_y - hh);
end

d.m_x2 = wrap32(d.m_x + d.m_w);
d.m_y2 = wrap32(d.m_y + d.m_h);
end
