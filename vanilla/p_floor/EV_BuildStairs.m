function rtn = EV_BuildStairs(d, line, type)
%EV_BUILDSTAIRS  Build a staircase.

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

    % ALREADY MOVING?  IF SO, KEEP GOING...
    if d.sec_specialdata(sec) ~= 0
        continue;
    end

    % new floor thinker
    rtn = 1;
    id = d.newThinker();
    P_AddThinker(d, id, E.TH_FLOOR);
    d.sec_specialdata(sec) = id;
    switch type
        case E.build8
            speed = fix(E.FLOORSPEED / 4);
            stairsize = 8 * 65536;
        case E.turbo16
            speed = E.FLOORSPEED * 4;
            stairsize = 16 * 65536;
    end
    height = wrap32(d.sec_floorheight(sec) + stairsize);
    % type, crush, newspecial and texture are not set here in C, so they hold whatever
    % was in memory.
    d.th_data{id} = struct('type', 0, 'crush', false, 'sector', sec, 'direction', 1, ...
        'newspecial', 0, 'texture', 0, 'floordestheight', height, 'speed', speed);

    texture = d.sec_floorpic(sec);

    % Find next sector to raise
    % 1.	Find 2-sided line with same sector side[0]
    % 2.	Other side is the next sector to raise
    ok = 1;
    while ok
        ok = 0;
        for i = 0:d.sec_linecount(sec) - 1
            li = d.sec_linelist(d.sec_linestart(sec) + i);
            if ~bitand(d.ln_flags(li), E.ML_TWOSIDED)
                continue;
            end

            tsec = d.ln_frontsector(li);
            newsecnum = tsec - 1;

            if secnum ~= newsecnum
                continue;
            end

            tsec = d.ln_backsector(li);
            newsecnum = tsec - 1;

            if d.sec_floorpic(tsec) ~= texture
                continue;
            end

            height = wrap32(height + stairsize);

            if d.sec_specialdata(tsec) ~= 0
                continue;
            end

            sec = tsec;
            secnum = newsecnum;
            id = d.newThinker();

            P_AddThinker(d, id, E.TH_FLOOR);

            d.sec_specialdata(sec) = id;
            d.th_data{id} = struct('type', 0, 'crush', false, 'sector', sec, 'direction', 1, ...
                'newspecial', 0, 'texture', 0, 'floordestheight', height, 'speed', speed);
            ok = 1;
            break;
        end
    end
end
end
