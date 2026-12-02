function EV_LightTurnOn(d, line, bright)
%EV_LIGHTTURNON  Turn the lights of a line's tag on. As in C, once a search has set
%   bright, the later sectors of the tag use that value.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for sector = 1:d.numsectors
    if d.sec_tag(sector) == d.ln_tag(line)
        % bright = 0 means to search
        % for highest light level
        % surrounding sector
        if bright == 0
            for j = 0:d.sec_linecount(sector) - 1
                templine = d.sec_linelist(d.sec_linestart(sector) + j);
                temp = getNextSector(d, templine, sector);

                if temp == 0
                    continue;
                end

                if d.sec_lightlevel(temp) > bright
                    bright = d.sec_lightlevel(temp);
                end
            end
        end
        d.sec_lightlevel(sector) = bright;
    end
end
end
