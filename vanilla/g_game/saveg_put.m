function saveg_put(d, v)
%SAVEG_PUT  Append numbers to the save buffer.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

n = numel(v);
if d.save_p + n > numel(d.save_buf)
    d.save_buf = [d.save_buf zeros(1, max(n, numel(d.save_buf)))];
end
d.save_buf(d.save_p + 1 : d.save_p + n) = v;
d.save_p = d.save_p + n;
end
