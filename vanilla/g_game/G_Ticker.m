function G_Ticker(d)
%G_TICKER  One game tic: reborns, changes of game state, commands, then the world.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
% do player reborns if needed
for i = 1:4
    if d.playeringame(i) && d.pl_playerstate(i) == E.PST_REBORN
        G_DoReborn(d, i);
    end
end

% do things to change the game state
while d.gameaction ~= E.ga_nothing
    switch d.gameaction
        case E.ga_loadlevel
            G_DoLoadLevel(d);
        case E.ga_newgame
            G_DoNewGame(d);
        case E.ga_loadgame
            G_DoLoadGame(d);
        case E.ga_savegame
            G_DoSaveGame(d);
        case E.ga_playdemo
            G_DoPlayDemo(d);
        case E.ga_completed
            G_DoCompleted(d);
        case E.ga_victory
            F_StartFinale(d);
        case E.ga_worlddone
            G_DoWorldDone(d);
        case E.ga_screenshot
            M_ScreenShot(d);
            d.gameaction = E.ga_nothing;
    end
end

% get commands, check consistancy, and build new consistancy check
buf = mod(fix(d.gametic / d.ticdup), 12) + 1;

for i = 1:4
    if d.playeringame(i)
        d.cmd_forwardmove(i) = d.netcmd_forwardmove(i, buf);
        d.cmd_sidemove(i) = d.netcmd_sidemove(i, buf);
        d.cmd_angleturn(i) = d.netcmd_angleturn(i, buf);
        d.cmd_buttons(i) = d.netcmd_buttons(i, buf);
        d.cmd_chatchar(i) = d.netcmd_chatchar(i, buf);

        if d.demoplayback
            G_ReadDemoTiccmd(d, i);
            % The demo test, or -timedemo, ends here. C's I_Error and I_Quit do not return.
            if d.quitting || (d.demofinished && ~d.ui_ready), return; end
        end
        if d.demorecording
            G_WriteDemoTiccmd(d, i);
            if d.quitting, return; end
        end

        % check for turbo cheats
        if d.cmd_forwardmove(i) > 50 && ~bitand(d.gametic, 31) && bitand(floor(d.gametic / 32), 3) == i - 1
            names = {'Green: ', 'Indigo: ', 'Brown: ', 'Red: '};
            d.pl_message{d.consoleplayer} = sprintf('%s is turbo!', names{i});
        end
    end
end

% check for special buttons
for i = 1:4
    if d.playeringame(i)
        if bitand(d.cmd_buttons(i), E.BT_SPECIAL)
            switch bitand(d.cmd_buttons(i), E.BT_SPECIALMASK)
                case E.BTS_PAUSE
                    d.paused = ~d.paused;
                    if d.paused
                        S_PauseSound(d);
                    else
                        S_ResumeSound(d);
                    end
                case E.BTS_SAVEGAME
                    if isempty(d.savedescription)
                        d.savedescription = 'NET GAME';
                    end
                    d.savegameslot = floor(bitand(d.cmd_buttons(i), E.BTS_SAVEMASK) / 2^E.BTS_SAVESHIFT);
                    d.gameaction = E.ga_savegame;
            end
        end
    end
end

% do main actions
switch d.gamestate
    case E.GS_LEVEL
        P_Ticker(d);
        if d.ui_ready
            ST_Ticker(d);
            AM_Ticker(d);
            HU_Ticker(d);
        end
    case E.GS_INTERMISSION
        WI_Ticker(d);
    case E.GS_FINALE
        F_Ticker(d);
    case E.GS_DEMOSCREEN
        D_PageTicker(d);
end
end
