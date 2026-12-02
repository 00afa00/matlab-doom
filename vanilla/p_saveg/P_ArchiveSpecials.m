function P_ArchiveSpecials(d)
%P_ARCHIVESPECIALS  The sector movers and lights. Fire flickers and plats in stasis are not
%   saved, as in C. tc_ceiling 0, door 1, floor 2, plat 3, flash 4, strobe 5, glow 6, end 7.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
t = d.th_next(1);
while t ~= 1
    f = d.th_func(t);
    if f == 0
        if any(d.activeceilings(1:E.MAXCEILINGS) == t)
            putCeiling(d, t, 0);
        end
    elseif f == E.TH_CEILING
        putCeiling(d, t, f);
    elseif f == E.TH_VERTICALDOOR
        s = d.th_data{t};
        saveg_put(d, [1, s.type, s.sector, s.topheight, s.speed, s.direction, s.topwait, s.topcountdown]);
    elseif f == E.TH_FLOOR
        s = d.th_data{t};
        saveg_put(d, [2, s.type, s.crush, s.sector, s.direction, s.newspecial, s.texture, ...
            s.floordestheight, s.speed]);
    elseif f == E.TH_PLAT
        s = d.th_data{t};
        saveg_put(d, [3, f, s.sector, s.speed, s.low, s.high, s.wait, s.count, s.status, s.oldstatus, ...
            s.crush, s.tag, s.type]);
    elseif f == E.TH_LIGHTFLASH
        s = d.th_data{t};
        saveg_put(d, [4, s.sector, s.count, s.maxlight, s.minlight, s.maxtime, s.mintime]);
    elseif f == E.TH_STROBE
        s = d.th_data{t};
        saveg_put(d, [5, s.sector, s.count, s.minlight, s.maxlight, s.darktime, s.brighttime]);
    elseif f == E.TH_GLOW
        s = d.th_data{t};
        saveg_put(d, [6, s.sector, s.minlight, s.maxlight, s.direction]);
    end
    t = d.th_next(t);
end
% add a terminating marker
saveg_put(d, 7);
end

function putCeiling(d, t, f)
s = d.th_data{t};
saveg_put(d, [0, f, s.type, s.sector, s.bottomheight, s.topheight, s.speed, s.crush, s.direction, ...
    s.tag, s.olddirection]);
end
