function T_PlatRaise(d, id)
%T_PLATRAISE  Move a plat up and down.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
plat = d.th_data{id};

switch plat.status
    case E.up
        res = T_MovePlane(d, plat.sector, plat.speed, plat.high, plat.crush, 0, 1);

        if plat.type == E.raiseAndChange || plat.type == E.raiseToNearestAndChange
            if bitand(d.leveltime, 7) == 0
                S_StartSector(d, plat.sector, E.sfx_stnmov);
            end
        end

        if res == E.crushed && ~plat.crush
            plat.count = plat.wait;
            plat.status = E.down;
            d.th_data{id} = plat;
            S_StartSector(d, plat.sector, E.sfx_pstart);
        else
            if res == E.pastdest
                plat.count = plat.wait;
                plat.status = E.waiting;
                d.th_data{id} = plat;
                S_StartSector(d, plat.sector, E.sfx_pstop);

                switch plat.type
                    case {E.blazeDWUS, E.downWaitUpStay}
                        P_RemoveActivePlat(d, id);

                    case {E.raiseAndChange, E.raiseToNearestAndChange}
                        P_RemoveActivePlat(d, id);
                end
            end
        end

    case E.down
        res = T_MovePlane(d, plat.sector, plat.speed, plat.low, false, 0, -1);

        if res == E.pastdest
            plat.count = plat.wait;
            plat.status = E.waiting;
            d.th_data{id} = plat;
            S_StartSector(d, plat.sector, E.sfx_pstop);
        end

    case E.waiting
        plat.count = plat.count - 1;
        if plat.count == 0
            if d.sec_floorheight(plat.sector) == plat.low
                plat.status = E.up;
            else
                plat.status = E.down;
            end
            d.th_data{id} = plat;
            S_StartSector(d, plat.sector, E.sfx_pstart);
        end
        d.th_data{id} = plat;

    case E.in_stasis

end
end
