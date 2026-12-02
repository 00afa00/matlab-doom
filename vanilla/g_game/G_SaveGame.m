function G_SaveGame(d, slot, description)
%G_SAVEGAME  Called by the menu task. Description is a 24 byte text string.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.savegameslot = slot;
d.savedescription = description;
d.sendsave = true;
end
