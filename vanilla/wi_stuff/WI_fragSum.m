function frags = WI_fragSum(d, playernum)
%WI_FRAGSUM  A player's frags. Own frags count against. playernum is 1 to 4.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

frags = 0;
f = d.wminfo.plyr(playernum).frags;
for i = 1:4
    if d.playeringame(i) && i ~= playernum
        frags = frags + f(i);
    end
end
% JDC hack - negative frags.
frags = frags - f(playernum);
end
