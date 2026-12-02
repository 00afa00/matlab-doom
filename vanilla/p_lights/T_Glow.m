function T_Glow(d, id)
%T_GLOW  One tic of a glowing light.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

g = d.th_data{id};
switch g.direction
    case -1
        % DOWN
        d.sec_lightlevel(g.sector) = d.sec_lightlevel(g.sector) - d.E.GLOWSPEED;
        if d.sec_lightlevel(g.sector) <= g.minlight
            d.sec_lightlevel(g.sector) = d.sec_lightlevel(g.sector) + d.E.GLOWSPEED;
            g.direction = 1;
        end

    case 1
        % UP
        d.sec_lightlevel(g.sector) = d.sec_lightlevel(g.sector) + d.E.GLOWSPEED;
        if d.sec_lightlevel(g.sector) >= g.maxlight
            d.sec_lightlevel(g.sector) = d.sec_lightlevel(g.sector) - d.E.GLOWSPEED;
            g.direction = -1;
        end
end
d.th_data{id} = g;
end
