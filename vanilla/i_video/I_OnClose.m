function I_OnClose(d)
%I_ONCLOSE  The window's close button: the game ends, and keeps its settings as Quit does.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.quitting = true;
try
    M_SaveDefaults(d);
catch err
    fprintf('Settings not saved: %s\n', err.message);
end
I_ShutdownGraphics(d);
end
