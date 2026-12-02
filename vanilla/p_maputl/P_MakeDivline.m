function dl = P_MakeDivline(d, ln)
%P_MAKEDIVLINE  The divline of a line, as a struct.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

v1 = d.ln_v1(ln);
dl.x = d.vx(v1);
dl.y = d.vy(v1);
dl.dx = d.ln_dx(ln);
dl.dy = d.ln_dy(ln);
end
