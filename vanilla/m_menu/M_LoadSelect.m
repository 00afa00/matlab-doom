function M_LoadSelect(d, choice)
%M_LOADSELECT  User wants to load this game.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

G_LoadGame(d, G_SaveName(d, choice));
M_ClearMenus(d);
end
