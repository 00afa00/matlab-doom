function P_UnArchiveSpecials(d)
%P_UNARCHIVESPECIALS  Read the sector movers and lights back.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
while true
    tclass = saveg_get(d, 1);
    switch tclass
        case 7
            return;                         % end of list
        case 0
            v = saveg_get(d, 10);
            id = d.newThinker();
            d.th_data{id} = struct('type', v(2), 'sector', v(3), 'bottomheight', v(4), 'topheight', v(5), ...
                'speed', v(6), 'crush', v(7) ~= 0, 'direction', v(8), 'tag', v(9), 'olddirection', v(10));
            d.sec_specialdata(v(3)) = id;
            P_AddThinker(d, id, v(1));      % 0 is NULL for one in stasis, else T_MoveCeiling
            P_AddActiveCeiling(d, id);
        case 1
            v = saveg_get(d, 7);
            id = d.newThinker();
            d.th_data{id} = struct('type', v(1), 'sector', v(2), 'topheight', v(3), 'speed', v(4), ...
                'direction', v(5), 'topwait', v(6), 'topcountdown', v(7));
            d.sec_specialdata(v(2)) = id;
            P_AddThinker(d, id, E.TH_VERTICALDOOR);
        case 2
            v = saveg_get(d, 8);
            id = d.newThinker();
            d.th_data{id} = struct('type', v(1), 'crush', v(2) ~= 0, 'sector', v(3), 'direction', v(4), ...
                'newspecial', v(5), 'texture', v(6), 'floordestheight', v(7), 'speed', v(8));
            d.sec_specialdata(v(3)) = id;
            P_AddThinker(d, id, E.TH_FLOOR);
        case 3
            v = saveg_get(d, 12);
            id = d.newThinker();
            d.th_data{id} = struct('sector', v(2), 'speed', v(3), 'low', v(4), 'high', v(5), 'wait', v(6), ...
                'count', v(7), 'status', v(8), 'oldstatus', v(9), 'crush', v(10) ~= 0, 'tag', v(11), 'type', v(12));
            d.sec_specialdata(v(2)) = id;
            P_AddThinker(d, id, v(1));
            P_AddActivePlat(d, id);
        case 4
            v = saveg_get(d, 6);
            id = d.newThinker();
            d.th_data{id} = struct('sector', v(1), 'count', v(2), 'maxlight', v(3), 'minlight', v(4), ...
                'maxtime', v(5), 'mintime', v(6));
            P_AddThinker(d, id, E.TH_LIGHTFLASH);
        case 5
            v = saveg_get(d, 6);
            id = d.newThinker();
            d.th_data{id} = struct('sector', v(1), 'count', v(2), 'minlight', v(3), 'maxlight', v(4), ...
                'darktime', v(5), 'brighttime', v(6));
            P_AddThinker(d, id, E.TH_STROBE);
        case 6
            v = saveg_get(d, 4);
            id = d.newThinker();
            d.th_data{id} = struct('sector', v(1), 'minlight', v(2), 'maxlight', v(3), 'direction', v(4));
            P_AddThinker(d, id, E.TH_GLOW);
        otherwise
            error('doom:P_UnArchiveSpecials', 'P_UnarchiveSpecials:Unknown tclass %d in savegame', tclass);
    end
end
end
