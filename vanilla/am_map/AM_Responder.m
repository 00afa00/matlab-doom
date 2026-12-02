function rc = AM_Responder(d, ev)
%AM_RESPONDER  Handle events (user inputs) in automap mode. Returns a logical.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

ev_keydown = 0;
ev_keyup = 1;
AM_PANDOWNKEY = 175;    % KEY_DOWNARROW
AM_PANUPKEY = 173;      % KEY_UPARROW
AM_PANRIGHTKEY = 174;   % KEY_RIGHTARROW
AM_PANLEFTKEY = 172;    % KEY_LEFTARROW
AM_ZOOMINKEY = 61;      % '='
AM_ZOOMOUTKEY = 45;     % '-'
AM_STARTKEY = 9;        % KEY_TAB
AM_ENDKEY = 9;          % KEY_TAB
AM_GOBIGKEY = 48;       % '0'
AM_FOLLOWKEY = 102;     % 'f'
AM_GRIDKEY = 103;       % 'g'
AM_MARKKEY = 109;       % 'm'
AM_CLEARMARKKEY = 99;   % 'c'
F_PANINC = 4;           % moves 140 pixels in 1 second
M_ZOOMIN = 66846;       % (int) (1.02*FRACUNIT), goes to 2x in 1 second
M_ZOOMOUT = 64250;      % (int) (FRACUNIT/1.02), pulls out to 0.5x in 1 second

rc = false;

if ~d.automapactive
    if ev.type == ev_keydown && ev.data1 == AM_STARTKEY
        AM_Start(d);
        d.viewactive = false;
        rc = true;
    end

elseif ev.type == ev_keydown
    S = dstrings();
    rc = true;
    switch ev.data1
        case AM_PANRIGHTKEY     % pan right
            if ~d.followplayer
                d.m_paninc_x = FixedMul(wrap32(F_PANINC * 65536), d.scale_ftom);
            else
                rc = false;
            end
        case AM_PANLEFTKEY      % pan left
            if ~d.followplayer
                d.m_paninc_x = -FixedMul(wrap32(F_PANINC * 65536), d.scale_ftom);
            else
                rc = false;
            end
        case AM_PANUPKEY        % pan up
            if ~d.followplayer
                d.m_paninc_y = FixedMul(wrap32(F_PANINC * 65536), d.scale_ftom);
            else
                rc = false;
            end
        case AM_PANDOWNKEY      % pan down
            if ~d.followplayer
                d.m_paninc_y = -FixedMul(wrap32(F_PANINC * 65536), d.scale_ftom);
            else
                rc = false;
            end
        case AM_ZOOMOUTKEY      % zoom out
            d.mtof_zoommul = M_ZOOMOUT;
            d.ftom_zoommul = M_ZOOMIN;
        case AM_ZOOMINKEY       % zoom in
            d.mtof_zoommul = M_ZOOMIN;
            d.ftom_zoommul = M_ZOOMOUT;
        case AM_ENDKEY
            d.am_bigstate = 0;
            d.viewactive = true;
            AM_Stop(d);
        case AM_GOBIGKEY
            d.am_bigstate = ~d.am_bigstate;
            if d.am_bigstate
                AM_saveScaleAndLoc(d);
                AM_minOutWindowScale(d);
            else
                AM_restoreScaleAndLoc(d);
            end
        case AM_FOLLOWKEY
            d.followplayer = ~d.followplayer;
            d.f_oldloc_x = d.E.MAXINT;
            if d.followplayer
                d.pl_message{d.am_plr} = S.AMSTR_FOLLOWON;
            else
                d.pl_message{d.am_plr} = S.AMSTR_FOLLOWOFF;
            end
        case AM_GRIDKEY
            d.am_grid = ~d.am_grid;
            if d.am_grid
                d.pl_message{d.am_plr} = S.AMSTR_GRIDON;
            else
                d.pl_message{d.am_plr} = S.AMSTR_GRIDOFF;
            end
        case AM_MARKKEY
            d.pl_message{d.am_plr} = sprintf('%s %d', S.AMSTR_MARKEDSPOT, d.markpointnum);
            AM_addMark(d);
        case AM_CLEARMARKKEY
            AM_clearMarks(d);
            d.pl_message{d.am_plr} = S.AMSTR_MARKSCLEARED;
        otherwise
            d.am_cheatstate = 0;
            rc = false;
    end
    if ~d.deathmatch
        [d.cheat_amap, cheat] = cht_CheckCheat(d, d.cheat_amap, ev.data1);
        if cheat
            rc = false;
            d.am_cheating = rem(d.am_cheating + 1, 3);
        end
    end

elseif ev.type == ev_keyup
    rc = false;
    switch ev.data1
        case AM_PANRIGHTKEY
            if ~d.followplayer, d.m_paninc_x = 0; end
        case AM_PANLEFTKEY
            if ~d.followplayer, d.m_paninc_x = 0; end
        case AM_PANUPKEY
            if ~d.followplayer, d.m_paninc_y = 0; end
        case AM_PANDOWNKEY
            if ~d.followplayer, d.m_paninc_y = 0; end
        case {AM_ZOOMOUTKEY, AM_ZOOMINKEY}
            d.mtof_zoommul = 65536;
            d.ftom_zoommul = 65536;
    end
end
end

function AM_saveScaleAndLoc(d)
d.old_m_x = d.m_x;
d.old_m_y = d.m_y;
d.old_m_w = d.m_w;
d.old_m_h = d.m_h;
end

function AM_restoreScaleAndLoc(d)
d.m_w = d.old_m_w;
d.m_h = d.old_m_h;
if ~d.followplayer
    d.m_x = d.old_m_x;
    d.m_y = d.old_m_y;
else
    mo = d.pl_mo(d.am_plr);
    d.m_x = wrap32(d.mo_x(mo) - fix(d.m_w / 2));
    d.m_y = wrap32(d.mo_y(mo) - fix(d.m_h / 2));
end
d.m_x2 = wrap32(d.m_x + d.m_w);
d.m_y2 = wrap32(d.m_y + d.m_h);

% Change the scaling multipliers
d.scale_mtof = FixedDiv(wrap32(d.f_w * 65536), d.m_w);
d.scale_ftom = FixedDiv(65536, d.scale_mtof);
end

function AM_addMark(d)
% adds a marker at the current location
d.markpoints_x(d.markpointnum + 1) = wrap32(d.m_x + fix(d.m_w / 2));
d.markpoints_y(d.markpointnum + 1) = wrap32(d.m_y + fix(d.m_h / 2));
d.markpointnum = rem(d.markpointnum + 1, 10);
end
