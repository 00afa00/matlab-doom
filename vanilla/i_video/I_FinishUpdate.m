function I_FinishUpdate(d)
%I_FINISHUPDATE  Shows screens[0]. With a fake clock, only keeps the hash and count of frames.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.fakeclock
    d.pixelSum = I_ScreenHash(d);
    d.frameCounter = d.frameCounter + 1;
    if ~isempty(d.i_capture), d.i_capture(d); end
    return;
end
% Wipes do not go back to D_DoomLoop for a long time, and the sound must not run dry.
I_UpdateSound(d);
if isempty(d.i_im), return; end
set(d.i_im, 'CData', d.scr0);
drawnow;
end
