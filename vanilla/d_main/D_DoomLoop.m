function D_DoomLoop(d)
%D_DOOMLOOP  Run frames until I_Quit, or the end of a timed demo.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.demorecording
    G_BeginRecording(d);
end
I_InitGraphics(d);
while ~d.quitting
    D_RunFrame(d);
end
end
