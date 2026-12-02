function f = twoSided(d, sector, line)
%TWOSIDED  Whether a line of a sector is two-sided, given a sector id and a 0-based line index.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

f = bitand(d.ln_flags(d.sec_linelist(d.sec_linestart(sector) + line)), d.E.ML_TWOSIDED);
end
