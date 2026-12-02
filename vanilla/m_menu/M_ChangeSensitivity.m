function M_ChangeSensitivity(d, choice)
%M_CHANGESENSITIVITY  Mouse sensitivity.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

switch choice
    case 0
        if d.mouseSensitivity
            d.mouseSensitivity = d.mouseSensitivity - 1;
        end
    case 1
        if d.mouseSensitivity < 9
            d.mouseSensitivity = d.mouseSensitivity + 1;
        end
end
end
