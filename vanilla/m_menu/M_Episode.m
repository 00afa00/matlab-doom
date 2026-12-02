function M_Episode(d, choice)
%M_EPISODE  An episode was chosen.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if strcmp(d.gamemode, 'shareware') && choice
    M_StartMessage(d, sprintf('this is the shareware version of doom.\n\nyou need to order the entire trilogy.\n\npress a key.'), [], false);
    M_SetupNextMenu(d, 'ReadDef1');
    return;
end
% Yet another hack...
if strcmp(d.gamemode, 'registered') && choice > 2
    fprintf(2, 'M_Episode: 4th episode requires UltimateDOOM\n');
    choice = 0;
end
d.epi = choice;
M_SetupNextMenu(d, 'NewDef');
end
