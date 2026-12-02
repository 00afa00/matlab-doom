function s = getSector(d, currentSector, line, side)
%GETSECTOR  A sector id, given a sector id, a 0-based line index in the sector and the side (0/1).

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

s = d.sd_sector(d.ln_sidenum(d.sec_linelist(d.sec_linestart(currentSector) + line), side + 1));
end
