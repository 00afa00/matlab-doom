function I_WaitVBL(d, count)
%I_WAITVBL  Waits count / 70 of a second, keeping sound going. Nothing with a fake clock.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.fakeclock, return; end
t = tic;
while toc(t) < count / 70
    I_UpdateSound(d);
    pause(0.02);
end
end
