function v = saveg_get(d, n)
%SAVEG_GET  The next numbers of the save buffer.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

v = d.save_buf(d.save_p + 1 : d.save_p + n);
d.save_p = d.save_p + n;
end
