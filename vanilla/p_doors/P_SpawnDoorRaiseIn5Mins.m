function P_SpawnDoorRaiseIn5Mins(d, sec, secnum) %#ok<INUSD>
%P_SPAWNDOORRAISEIN5MINS  Spawn a door that opens after 5 minutes.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

id = d.newThinker();

P_AddThinker(d, id, E.TH_VERTICALDOOR);

d.sec_specialdata(sec) = id;
d.sec_special(sec) = 0;

topheight = P_FindLowestCeilingSurrounding(d, sec);
topheight = wrap32(topheight - 4 * 65536);
d.th_data{id} = struct('type', E.raiseIn5Mins, 'sector', sec, 'topheight', topheight, ...
    'speed', E.VDOORSPEED, 'direction', 2, 'topwait', E.VDOORWAIT, 'topcountdown', 5 * 60 * 35);
end
