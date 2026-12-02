function D_PageDrawer(d)
%D_PAGEDRAWER  The title and credit pages.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

V_DrawPatch(d, 0, 0, 0, d.pagename);
end
