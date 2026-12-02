function G_WorldDone(d)
%G_WORLDDONE  The intermission is over.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.gameaction = d.E.ga_worlddone;

if d.secretexit
    d.pl_didsecret(d.consoleplayer) = 1;
end

if strcmp(d.gamemode, 'commercial')
    switch d.gamemap
        case {15, 31}
            if d.secretexit
                F_StartFinale(d);
            end
        case {6, 11, 20, 30}
            F_StartFinale(d);
    end
end
end
