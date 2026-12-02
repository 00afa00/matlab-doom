function P_InitThinkers(d)
%P_INITTHINKERS  An empty thinker list. Id 1 is the list's head and tail.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.th_capacity == 0, d.grow(4096); end
d.th_count = 1;
d.th_prev(1) = 1;
d.th_next(1) = 1;
d.th_func(1) = 0;
end
