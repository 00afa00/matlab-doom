function G_TimeDemo(d, name)
%G_TIMEDEMO  Play a demo as fast as possible and report the time.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.nodrawers = M_CheckParm(d, '-nodraw') > 0;
d.noblit = M_CheckParm(d, '-noblit') > 0;
d.timingdemo = true;
d.singletics = true;
d.defdemoname = name;
d.gameaction = d.E.ga_playdemo;
end
