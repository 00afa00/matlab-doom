function I_Quit(d)
%I_QUIT  Shuts down as C does, and sets d.quitting. MATLAB stays open: D_DoomLoop ends at this.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.quitting = true;
if exist('D_QuitNetGame', 'file'), D_QuitNetGame(d); end
I_ShutdownSound(d);
I_ShutdownMusic(d);
if exist('M_SaveDefaults', 'file'), M_SaveDefaults(d); end
I_ShutdownGraphics(d);
end
