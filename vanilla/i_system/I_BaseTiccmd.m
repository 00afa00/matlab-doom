function cmd = I_BaseTiccmd(~)
%I_BASETICCMD  The ticcmd that G_BuildTiccmd starts from: all zero, as in C.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

cmd = struct('forwardmove', 0, 'sidemove', 0, 'angleturn', 0, 'consistancy', 0, 'chatchar', 0, 'buttons', 0);
end
