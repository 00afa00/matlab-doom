function P_AddThinker(d, t, func)
%P_ADDTHINKER  Add a thinker at the end of the list. FUNC is a d.E.TH_* value.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.th_func(t) = func;
last = d.th_prev(1);
d.th_next(last) = t;
d.th_next(t) = 1;
d.th_prev(t) = last;
d.th_prev(1) = t;
end
