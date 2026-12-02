function p = STlib_initPercent(d, x, y, pl, num, on, percent)
%STLIB_INITPERCENT  A number widget of 3 digits with a percent sign.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

p = struct('n', STlib_initNum(d, x, y, pl, num, on, 3), 'p', percent);
end
