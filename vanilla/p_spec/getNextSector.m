function s = getNextSector(d, line, sec)
%GETNEXTSECTOR  The sector next to the current one across a line, 0 if the line is not two-sided.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~bitand(d.ln_flags(line), d.E.ML_TWOSIDED)
    s = 0;
    return;
end

if d.ln_frontsector(line) == sec
    s = d.ln_backsector(line);
    return;
end

s = d.ln_frontsector(line);
end
