function T_VerticalDoor(d, id)
%T_VERTICALDOOR  One tic of a door. The sliding door code of p_doors.c is compiled out in C,
%   so it is not translated.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
door = d.th_data{id};

switch door.direction
    case 0
        % WAITING
        door.topcountdown = door.topcountdown - 1;
        if door.topcountdown == 0
            switch door.type
                case E.blazeRaise
                    door.direction = -1; % time to go back down
                    d.th_data{id} = door;
                    S_StartSector(d, door.sector, E.sfx_bdcls);

                case E.normal
                    door.direction = -1; % time to go back down
                    d.th_data{id} = door;
                    S_StartSector(d, door.sector, E.sfx_dorcls);

                case E.close30ThenOpen
                    door.direction = 1;
                    d.th_data{id} = door;
                    S_StartSector(d, door.sector, E.sfx_doropn);
            end
        end
        d.th_data{id} = door;

    case 2
        % INITIAL WAIT
        door.topcountdown = door.topcountdown - 1;
        if door.topcountdown == 0
            switch door.type
                case E.raiseIn5Mins
                    door.direction = 1;
                    door.type = E.normal;
                    d.th_data{id} = door;
                    S_StartSector(d, door.sector, E.sfx_doropn);
            end
        end
        d.th_data{id} = door;

    case -1
        % DOWN
        res = T_MovePlane(d, door.sector, door.speed, d.sec_floorheight(door.sector), ...
            false, 1, door.direction);
        if res == E.pastdest
            switch door.type
                case {E.blazeRaise, E.blazeClose}
                    d.sec_specialdata(door.sector) = 0;
                    P_RemoveThinker(d, id); % unlink and free
                    S_StartSector(d, door.sector, E.sfx_bdcls);

                case {E.normal, E.close}
                    d.sec_specialdata(door.sector) = 0;
                    P_RemoveThinker(d, id); % unlink and free

                case E.close30ThenOpen
                    door.direction = 0;
                    door.topcountdown = 35 * 30;
                    d.th_data{id} = door;
            end
        elseif res == E.crushed
            switch door.type
                case {E.blazeClose, E.close} % DO NOT GO BACK UP!

                otherwise
                    door.direction = 1;
                    d.th_data{id} = door;
                    S_StartSector(d, door.sector, E.sfx_doropn);
            end
        end

    case 1
        % UP
        res = T_MovePlane(d, door.sector, door.speed, door.topheight, false, 1, door.direction);

        if res == E.pastdest
            switch door.type
                case {E.blazeRaise, E.normal}
                    door.direction = 0; % wait at top
                    door.topcountdown = door.topwait;
                    d.th_data{id} = door;

                case {E.close30ThenOpen, E.blazeOpen, E.open}
                    d.sec_specialdata(door.sector) = 0;
                    P_RemoveThinker(d, id); % unlink and free
            end
        end
end
end
