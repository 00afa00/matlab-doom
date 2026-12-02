function M_SaveSelect(d, choice)
%M_SAVESELECT  User wants to save. Start string input for M_Responder.
% we are going to be intercepting all chars

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.saveStringEnter = 1;
d.saveSlot = choice;
d.saveOldString = d.savegamestrings{choice + 1};
if strcmp(d.savegamestrings{choice + 1}, 'empty slot')
    d.savegamestrings{choice + 1} = '';
end
d.saveCharIndex = numel(d.savegamestrings{choice + 1});
end
