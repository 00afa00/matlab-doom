function eaten = G_Responder(d, ev)
%G_RESPONDER  Get info needed to make ticcmds for the players.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
% allow spy mode changes even during the demo
if d.gamestate == E.GS_LEVEL && ev.type == E.ev_keydown ...
        && ev.data1 == E.KEY_F12 && (d.singledemo || ~d.deathmatch)
    % spy mode
    while true
        d.displayplayer = d.displayplayer + 1;
        if d.displayplayer == 5
            d.displayplayer = 1;
        end
        if ~(~d.playeringame(d.displayplayer) && d.displayplayer ~= d.consoleplayer)
            break;
        end
    end
    eaten = true;
    return;
end

% any other key pops up menu if in demos
if d.gameaction == E.ga_nothing && ~d.singledemo && (d.demoplayback || d.gamestate == E.GS_DEMOSCREEN)
    if ev.type == E.ev_keydown || (ev.type == E.ev_mouse && ev.data1) || (ev.type == E.ev_joystick && ev.data1)
        M_StartControlPanel(d);
        eaten = true;
        return;
    end
    eaten = false;
    return;
end

if d.gamestate == E.GS_LEVEL
    if HU_Responder(d, ev)
        eaten = true;                       % chat ate the event
        return;
    end
    if ST_Responder(d, ev)
        eaten = true;                       % status window ate it
        return;
    end
    if AM_Responder(d, ev)
        eaten = true;                       % automap ate it
        return;
    end
end

if d.gamestate == E.GS_FINALE
    if F_Responder(d, ev)
        eaten = true;                       % finale ate the event
        return;
    end
end

switch ev.type
    case E.ev_keydown
        if ev.data1 == E.KEY_PAUSE
            d.sendpause = true;
            eaten = true;
            return;
        end
        if ev.data1 < 256
            d.gamekeydown(ev.data1 + 1) = true;
        end
        eaten = true;                       % eat key down events
    case E.ev_keyup
        if ev.data1 < 256
            d.gamekeydown(ev.data1 + 1) = false;
        end
        eaten = false;                      % always let key up events filter down
    case E.ev_mouse
        d.mousearray(2) = bitand(ev.data1, 1);
        d.mousearray(3) = bitand(ev.data1, 2);
        d.mousearray(4) = bitand(ev.data1, 4);
        d.mousex = fix(ev.data2 * (d.mouseSensitivity + 5) / 10);
        d.mousey = fix(ev.data3 * (d.mouseSensitivity + 5) / 10);
        eaten = true;                       % eat events
    case E.ev_joystick
        d.joyarray(2) = bitand(ev.data1, 1);
        d.joyarray(3) = bitand(ev.data1, 2);
        d.joyarray(4) = bitand(ev.data1, 4);
        d.joyarray(5) = bitand(ev.data1, 8);
        d.joyxmove = ev.data2;
        d.joyymove = ev.data3;
        eaten = true;                       % eat events
    otherwise
        eaten = false;
end
end
