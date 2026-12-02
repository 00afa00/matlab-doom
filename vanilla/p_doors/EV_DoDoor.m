function rtn = EV_DoDoor(d, line, type)
%EV_DODOOR  Start the doors of a line's tag. LINE may be negative: see P_FindSectorFromLineTag.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

secnum = -1;
rtn = 0;

while true
    secnum = P_FindSectorFromLineTag(d, line, secnum);
    if secnum < 0
        break;
    end
    sec = secnum + 1;
    if d.sec_specialdata(sec) ~= 0
        continue;
    end

    % new door thinker
    rtn = 1;
    id = d.newThinker();
    P_AddThinker(d, id, E.TH_VERTICALDOOR);
    d.sec_specialdata(sec) = id;

    door = struct('type', type, 'sector', sec, 'topheight', 0, 'speed', E.VDOORSPEED, ...
        'direction', 0, 'topwait', E.VDOORWAIT, 'topcountdown', 0);

    switch type
        case E.blazeClose
            door.topheight = P_FindLowestCeilingSurrounding(d, sec);
            door.topheight = wrap32(door.topheight - 4 * 65536);
            door.direction = -1;
            door.speed = E.VDOORSPEED * 4;
            d.th_data{id} = door;
            S_StartSector(d, door.sector, E.sfx_bdcls);

        case E.close
            door.topheight = P_FindLowestCeilingSurrounding(d, sec);
            door.topheight = wrap32(door.topheight - 4 * 65536);
            door.direction = -1;
            d.th_data{id} = door;
            S_StartSector(d, door.sector, E.sfx_dorcls);

        case E.close30ThenOpen
            door.topheight = d.sec_ceilingheight(sec);
            door.direction = -1;
            d.th_data{id} = door;
            S_StartSector(d, door.sector, E.sfx_dorcls);

        case {E.blazeRaise, E.blazeOpen}
            door.direction = 1;
            door.topheight = P_FindLowestCeilingSurrounding(d, sec);
            door.topheight = wrap32(door.topheight - 4 * 65536);
            door.speed = E.VDOORSPEED * 4;
            d.th_data{id} = door;
            if door.topheight ~= d.sec_ceilingheight(sec)
                S_StartSector(d, door.sector, E.sfx_bdopn);
            end

        case {E.normal, E.open}
            door.direction = 1;
            door.topheight = P_FindLowestCeilingSurrounding(d, sec);
            door.topheight = wrap32(door.topheight - 4 * 65536);
            d.th_data{id} = door;
            if door.topheight ~= d.sec_ceilingheight(sec)
                S_StartSector(d, door.sector, E.sfx_doropn);
            end
    end
    d.th_data{id} = door;
end
end
