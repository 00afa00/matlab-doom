function rtn = EV_DoDonut(d, line)
%EV_DODONUT  Special stuff that can not be categorized: raise slime around a lowering hole.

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
    s1 = secnum + 1;

    % ALREADY MOVING?  IF SO, KEEP GOING...
    if d.sec_specialdata(s1) ~= 0
        continue;
    end

    rtn = 1;
    s2 = getNextSector(d, d.sec_linelist(d.sec_linestart(s1)), s1);
    for i = 0:d.sec_linecount(s2) - 1
        li = d.sec_linelist(d.sec_linestart(s2) + i);
        % C has (!flags & ML_TWOSIDED) here, and this precedence makes it always 0.
        if bitand(double(d.ln_flags(li) == 0), E.ML_TWOSIDED) ~= 0 || d.ln_backsector(li) == s1
            continue;
        end
        s3 = d.ln_backsector(li);

        % Spawn rising slime
        id = d.newThinker();
        P_AddThinker(d, id, E.TH_FLOOR);
        d.sec_specialdata(s2) = id;
        d.th_data{id} = struct('type', E.donutRaise, 'crush', false, 'sector', s2, ...
            'direction', 1, 'newspecial', 0, 'texture', d.sec_floorpic(s3), ...
            'floordestheight', d.sec_floorheight(s3), 'speed', fix(E.FLOORSPEED / 2));

        % Spawn lowering donut-hole
        id = d.newThinker();
        P_AddThinker(d, id, E.TH_FLOOR);
        d.sec_specialdata(s1) = id;
        d.th_data{id} = struct('type', E.lowerFloor, 'crush', false, 'sector', s1, ...
            'direction', -1, 'newspecial', 0, 'texture', 0, ...
            'floordestheight', d.sec_floorheight(s3), 'speed', fix(E.FLOORSPEED / 2));
        break;
    end
end
end
