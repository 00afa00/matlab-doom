function t = I_GetTime(d)
%I_GETTIME  The clock in tics of 1/35 second. With d.fakeclock, one more on every call.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.fakeclock
    t = d.i_faketime;
    d.i_faketime = t + 1;
else
    if isempty(d.i_basetime), d.i_basetime = tic; end
    t = floor(toc(d.i_basetime) * 35);
end
end
