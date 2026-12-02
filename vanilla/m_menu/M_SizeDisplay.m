function M_SizeDisplay(d, choice)
%M_SIZEDISPLAY  Make the view smaller or larger.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

switch choice
    case 0
        if d.screenSize > 0
            d.screenblocks = d.screenblocks - 1;
            d.screenSize = d.screenSize - 1;
        end
    case 1
        if d.screenSize < 8
            d.screenblocks = d.screenblocks + 1;
            d.screenSize = d.screenSize + 1;
        end
end
R_SetViewSize(d, d.screenblocks, d.detailLevel);
end
