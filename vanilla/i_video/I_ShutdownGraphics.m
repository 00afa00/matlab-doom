function I_ShutdownGraphics(d)
%I_SHUTDOWNGRAPHICS  Gives the mouse back and closes the window. Safe to call more than once.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

I_ReleaseMouse(d);
fig = d.i_fig;
d.i_fig = [];
d.i_im = [];
if ~isempty(fig) && isvalid(fig), delete(fig); end
end
