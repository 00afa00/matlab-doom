function AM_activateNewScale(d)
%AM_ACTIVATENEWSCALE  Fit the window to the current scale, around its middle.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.m_x = wrap32(d.m_x + fix(d.m_w / 2));
d.m_y = wrap32(d.m_y + fix(d.m_h / 2));
d.m_w = FixedMul(wrap32(d.f_w * 65536), d.scale_ftom);
d.m_h = FixedMul(wrap32(d.f_h * 65536), d.scale_ftom);
d.m_x = wrap32(d.m_x - fix(d.m_w / 2));
d.m_y = wrap32(d.m_y - fix(d.m_h / 2));
d.m_x2 = wrap32(d.m_x + d.m_w);
d.m_y2 = wrap32(d.m_y + d.m_h);
end
