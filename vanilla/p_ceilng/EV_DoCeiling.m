function rtn = EV_DoCeiling(d, line, type)
%EV_DOCEILING  Move a ceiling up/down and all around!

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

secnum = -1;
rtn = 0;

% Reactivate in-stasis ceilings...for certain types.
switch type
    case {E.fastCrushAndRaise, E.silentCrushAndRaise, E.crushAndRaise}
        P_ActivateInStasisCeiling(d, line);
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

    % new door thinker
    rtn = 1;
    id = d.newThinker();
    P_AddThinker(d, id, E.TH_CEILING);
    d.sec_specialdata(sec) = id;
    ceiling = struct('type', 0, 'sector', sec, 'bottomheight', 0, 'topheight', 0, 'speed', 0, ...
        'crush', false, 'direction', 0, 'tag', 0, 'olddirection', 0);

    switch type
        case E.fastCrushAndRaise
            ceiling.crush = true;
            ceiling.topheight = d.sec_ceilingheight(sec);
            ceiling.bottomheight = wrap32(d.sec_floorheight(sec) + 8 * 65536);
            ceiling.direction = -1;
            ceiling.speed = E.CEILSPEED * 2;

        case {E.silentCrushAndRaise, E.crushAndRaise, E.lowerAndCrush, E.lowerToFloor}
            if type == E.silentCrushAndRaise || type == E.crushAndRaise
                ceiling.crush = true;
                ceiling.topheight = d.sec_ceilingheight(sec);
            end
            ceiling.bottomheight = d.sec_floorheight(sec);
            if type ~= E.lowerToFloor
                ceiling.bottomheight = wrap32(ceiling.bottomheight + 8 * 65536);
            end
            ceiling.direction = -1;
            ceiling.speed = E.CEILSPEED;

        case E.raiseToHighest
            ceiling.topheight = P_FindHighestCeilingSurrounding(d, sec);
            ceiling.direction = 1;
            ceiling.speed = E.CEILSPEED;
    end

    ceiling.tag = d.sec_tag(sec);
    ceiling.type = type;
    d.th_data{id} = ceiling;
    P_AddActiveCeiling(d, id);
end
end
