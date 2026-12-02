function M_QuickLoad(d)
%M_QUICKLOAD  Load the game of the quicksave slot.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.netgame
    M_StartMessage(d, sprintf('you can''t quickload during a netgame!\n\npress a key.'), [], false);
    return;
end
if d.quickSaveSlot < 0
    M_StartMessage(d, sprintf('you haven''t picked a quicksave slot yet!\n\npress a key.'), [], false);
    return;
end
d.tempstring = sprintf('do you want to quickload the game named\n\n''%s''?\n\npress y or n.', ...
    d.savegamestrings{d.quickSaveSlot + 1});
M_StartMessage(d, d.tempstring, @M_QuickLoadResponse, true);
end
