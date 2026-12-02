function P_SpawnDoorCloseIn30(d, sec)
%P_SPAWNDOORCLOSEIN30  Spawn a door that closes after 30 seconds.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

id = d.newThinker();

P_AddThinker(d, id, E.TH_VERTICALDOOR);

d.sec_specialdata(sec) = id;
d.sec_special(sec) = 0;

% topheight and topwait are not set here in C, so they hold whatever was in memory.
d.th_data{id} = struct('type', E.normal, 'sector', sec, 'topheight', 0, 'speed', E.VDOORSPEED, ...
    'direction', 0, 'topwait', 0, 'topcountdown', 30 * 35);
end
