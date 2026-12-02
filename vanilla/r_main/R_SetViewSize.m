function R_SetViewSize(d, blocks, detail)
%R_SETVIEWSIZE  Change nothing yet, because it might be in the middle of a refresh.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.setsizeneeded = true;
d.setblocks = blocks;
d.setdetail = detail;
end
