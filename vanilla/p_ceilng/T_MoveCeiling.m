function T_MoveCeiling(d, id)
%T_MOVECEILING  One tic of a moving ceiling.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
ceiling = d.th_data{id};

switch ceiling.direction
    case 0
        % IN STASIS

    case 1
        % UP
        res = T_MovePlane(d, ceiling.sector, ceiling.speed, ceiling.topheight, false, 1, ceiling.direction);

        if bitand(d.leveltime, 7) == 0
            switch ceiling.type
                case E.silentCrushAndRaise

                otherwise
                    S_StartSector(d, ceiling.sector, E.sfx_stnmov);
                    % ?
            end
        end

        if res == E.pastdest
            switch ceiling.type
                case E.raiseToHighest
                    P_RemoveActiveCeiling(d, id);

                case E.silentCrushAndRaise
                    S_StartSector(d, ceiling.sector, E.sfx_pstop);
                    ceiling.direction = -1;
                    d.th_data{id} = ceiling;

                case {E.fastCrushAndRaise, E.crushAndRaise}
                    ceiling.direction = -1;
                    d.th_data{id} = ceiling;
            end
        end

    case -1
        % DOWN
        res = T_MovePlane(d, ceiling.sector, ceiling.speed, ceiling.bottomheight, ceiling.crush, 1, ceiling.direction);

        if bitand(d.leveltime, 7) == 0
            switch ceiling.type
                case E.silentCrushAndRaise

                otherwise
                    S_StartSector(d, ceiling.sector, E.sfx_stnmov);
            end
        end

        if res == E.pastdest
            switch ceiling.type
                case E.silentCrushAndRaise
                    S_StartSector(d, ceiling.sector, E.sfx_pstop);
                    ceiling.speed = E.CEILSPEED;
                    ceiling.direction = 1;
                    d.th_data{id} = ceiling;

                case E.crushAndRaise
                    ceiling.speed = E.CEILSPEED;
                    ceiling.direction = 1;
                    d.th_data{id} = ceiling;

                case E.fastCrushAndRaise
                    ceiling.direction = 1;
                    d.th_data{id} = ceiling;

                case {E.lowerAndCrush, E.lowerToFloor}
                    P_RemoveActiveCeiling(d, id);
            end
        else % ( res != pastdest )
            if res == E.crushed
                switch ceiling.type
                    case {E.silentCrushAndRaise, E.crushAndRaise, E.lowerAndCrush}
                        ceiling.speed = fix(E.CEILSPEED / 8);
                        d.th_data{id} = ceiling;
                end
            end
        end
end
end
