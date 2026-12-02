function D_ProcessEvents(d)
%D_PROCESSEVENTS  Send all the events of the given timestamp down the responder chain.
% IF STORE DEMO, DO NOT ACCEPT INPUT

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if strcmp(d.gamemode, 'commercial') && W_CheckNumForName(d, 'map01') < 0
    return;
end
while d.eventtail ~= d.eventhead
    t = d.eventtail + 1;
    ev = struct('type', d.ev_type(t), 'data1', d.ev_data1(t), 'data2', d.ev_data2(t), 'data3', d.ev_data3(t));
    if ~M_Responder(d, ev)                  % else the menu ate the event
        G_Responder(d, ev);
    end
    if d.quitting, return; end
    d.eventtail = bitand(d.eventtail + 1, 63);
end
end
