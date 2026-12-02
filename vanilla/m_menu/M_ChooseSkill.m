function M_ChooseSkill(d, choice)
%M_CHOOSESKILL  A skill was chosen.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if choice == 4                              % nightmare
    M_StartMessage(d, sprintf('are you sure? this skill level\nisn''t even remotely fair.\n\npress y or n.'), ...
        @M_VerifyNightmare, true);
    return;
end
G_DeferedInitNew(d, choice, d.epi + 1, 1);
M_ClearMenus(d);
end
