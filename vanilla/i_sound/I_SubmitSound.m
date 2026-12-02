function I_SubmitSound(d)
%I_SUBMITSOUND  D_DoomLoop calls this every frame. With SNDSERV defined in doomdef.h, as here, it
%   does not call I_UpdateSound, so this does. Both mix only what the line lacks.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

I_UpdateSound(d);
end
