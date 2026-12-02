function D_Display(d)
%D_DISPLAY  Draw current display, possibly wiping it from the previous.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if d.nodrawers
    return;                                 % for comparative timing / profiling
end

redrawsbar = false;

% change the view size if needed
if d.setsizeneeded
    R_ExecuteSetViewSize(d);
    d.oldgamestate = -1;                    % force background redraw
    d.borderdrawcount = 3;
end

% save the current screen if about to wipe
if d.gamestate ~= d.wipegamestate
    wipe = true;
    wipe_StartScreen(d, 0, 0, 320, 200);
else
    wipe = false;
end

if d.gamestate == E.GS_LEVEL && d.gametic
    HU_Erase(d);
end

% do buffered drawing
switch d.gamestate
    case E.GS_LEVEL
        if d.gametic
            if d.automapactive
                AM_Drawer(d);
            end
            if wipe || (d.viewheight ~= 200 && d.fullscreen)
                redrawsbar = true;
            end
            if d.inhelpscreensstate && ~d.inhelpscreens
                redrawsbar = true;          % just put away the help screen
            end
            ST_Drawer(d, d.viewheight == 200, redrawsbar);
            d.fullscreen = d.viewheight == 200;
        end
    case E.GS_INTERMISSION
        WI_Drawer(d);
    case E.GS_FINALE
        F_Drawer(d);
    case E.GS_DEMOSCREEN
        D_PageDrawer(d);
end

% draw buffered stuff to screen
I_UpdateNoBlit(d);

% draw the view directly
if d.gamestate == E.GS_LEVEL && ~d.automapactive && d.gametic
    R_RenderPlayerView(d, d.displayplayer);
end

if d.gamestate == E.GS_LEVEL && d.gametic
    HU_Drawer(d);
end

% clean up border stuff
if d.gamestate ~= d.oldgamestate && d.gamestate ~= E.GS_LEVEL
    pal = W_CacheLumpName(d, 'PLAYPAL');
    I_SetPalette(d, pal(1:768));
end

% see if the border needs to be initially drawn
if d.gamestate == E.GS_LEVEL && d.oldgamestate ~= E.GS_LEVEL
    d.viewactivestate = false;              % view was not active
    R_FillBackScreen(d);                    % draw the pattern into the back screen
end

% see if the border needs to be updated to the screen
if d.gamestate == E.GS_LEVEL && ~d.automapactive && d.scaledviewwidth ~= 320
    if d.menuactive || d.menuactivestate || ~d.viewactivestate
        d.borderdrawcount = 3;
    end
    if d.borderdrawcount
        R_DrawViewBorder(d);                % erase old menu stuff
        d.borderdrawcount = d.borderdrawcount - 1;
    end
end

d.menuactivestate = d.menuactive;
d.viewactivestate = d.viewactive;
d.inhelpscreensstate = d.inhelpscreens;
d.oldgamestate = d.gamestate;
d.wipegamestate = d.gamestate;

% draw pause pic
if d.paused
    if d.automapactive
        y = 4;
    else
        y = d.viewwindowy + 4;
    end
    V_DrawPatchDirect(d, d.viewwindowx + fix((d.scaledviewwidth - 68) / 2), y, 0, 'M_PAUSE');
end

% menus go directly to the screen
M_Drawer(d);                                % menu is drawn even on top of everything
NetUpdate(d);                               % send out any new accumulation
if d.quitting, return; end

% normal update
if ~wipe
    I_FinishUpdate(d);                      % page flip or blit buffer
    if ~isempty(d.frame_hook), d.frame_hook(d); end
    return;
end

% wipe update
wipe_EndScreen(d, 0, 0, 320, 200);

wipestart = I_GetTime(d) - 1;

while true
    while true
        nowtime = I_GetTime(d);
        tics = nowtime - wipestart;
        if tics ~= 0, break; end
    end
    wipestart = nowtime;
    done = wipe_ScreenWipe(d, 1, 0, 0, 320, 200, tics);
    I_UpdateNoBlit(d);
    M_Drawer(d);                            % menu is drawn even on top of wipes
    I_FinishUpdate(d);                      % page flip or blit buffer
    if ~isempty(d.frame_hook), d.frame_hook(d); end
    if done || d.quitting, break; end
end
end
