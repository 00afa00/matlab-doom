function rtn = EV_DoPlat(d, line, type, amount)
%EV_DOPLAT  Do platforms. AMOUNT is only used for SOME platforms.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

secnum = -1;
rtn = 0;

% Activate all <type> plats that are in_stasis
switch type
    case E.perpetualRaise
        P_ActivateInStasis(d, d.ln_tag(line));
end

while true
    secnum = P_FindSectorFromLineTag(d, line, secnum);
    if secnum < 0
        break;
    end
    sec = secnum + 1;

    if d.sec_specialdata(sec) ~= 0
        continue;
    end

    % Find lowest & highest floors around sector
    rtn = 1;
    id = d.newThinker();
    P_AddThinker(d, id, E.TH_PLAT);

    % low is not set for all types in C, and otherwise holds whatever was in memory.
    plat = struct('sector', sec, 'speed', 0, 'low', 0, 'high', 0, 'wait', 0, 'count', 0, ...
        'status', 0, 'oldstatus', 0, 'crush', false, 'tag', d.ln_tag(line), 'type', type);
    d.sec_specialdata(plat.sector) = id;

    switch type
        case E.raiseToNearestAndChange
            plat.speed = fix(E.PLATSPEED / 2);
            d.sec_floorpic(sec) = d.sec_floorpic(d.sd_sector(d.ln_sidenum(line, 1)));
            plat.high = P_FindNextHighestFloor(d, sec, d.sec_floorheight(sec));
            plat.wait = 0;
            plat.status = E.up;
            % NO MORE DAMAGE, IF APPLICABLE
            d.sec_special(sec) = 0;

            d.th_data{id} = plat;
            S_StartSector(d, sec, E.sfx_stnmov);

        case E.raiseAndChange
            plat.speed = fix(E.PLATSPEED / 2);
            d.sec_floorpic(sec) = d.sec_floorpic(d.sd_sector(d.ln_sidenum(line, 1)));
            plat.high = wrap32(d.sec_floorheight(sec) + amount * 65536);
            plat.wait = 0;
            plat.status = E.up;

            d.th_data{id} = plat;
            S_StartSector(d, sec, E.sfx_stnmov);

        case E.downWaitUpStay
            plat.speed = E.PLATSPEED * 4;
            plat.low = P_FindLowestFloorSurrounding(d, sec);

            if plat.low > d.sec_floorheight(sec)
                plat.low = d.sec_floorheight(sec);
            end

            plat.high = d.sec_floorheight(sec);
            plat.wait = 35 * E.PLATWAIT;
            plat.status = E.down;
            d.th_data{id} = plat;
            S_StartSector(d, sec, E.sfx_pstart);

        case E.blazeDWUS
            plat.speed = E.PLATSPEED * 8;
            plat.low = P_FindLowestFloorSurrounding(d, sec);

            if plat.low > d.sec_floorheight(sec)
                plat.low = d.sec_floorheight(sec);
            end

            plat.high = d.sec_floorheight(sec);
            plat.wait = 35 * E.PLATWAIT;
            plat.status = E.down;
            d.th_data{id} = plat;
            S_StartSector(d, sec, E.sfx_pstart);

        case E.perpetualRaise
            plat.speed = E.PLATSPEED;
            plat.low = P_FindLowestFloorSurrounding(d, sec);

            if plat.low > d.sec_floorheight(sec)
                plat.low = d.sec_floorheight(sec);
            end

            plat.high = P_FindHighestFloorSurrounding(d, sec);

            if plat.high < d.sec_floorheight(sec)
                plat.high = d.sec_floorheight(sec);
            end

            plat.wait = 35 * E.PLATWAIT;
            plat.status = bitand(P_Random(d), 1);

            d.th_data{id} = plat;
            S_StartSector(d, sec, E.sfx_pstart);
    end
    d.th_data{id} = plat;
    P_AddActivePlat(d, id);
end
end
