function eaten = M_Responder(d, ev)
%M_RESPONDER  The control panel takes its keys here.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
ch = -1;

if ev.type == E.ev_joystick && d.joywait < I_GetTime(d)
    if ev.data3 == -1
        ch = E.KEY_UPARROW;
        d.joywait = I_GetTime(d) + 5;
    elseif ev.data3 == 1
        ch = E.KEY_DOWNARROW;
        d.joywait = I_GetTime(d) + 5;
    end
    if ev.data2 == -1
        ch = E.KEY_LEFTARROW;
        d.joywait = I_GetTime(d) + 2;
    elseif ev.data2 == 1
        ch = E.KEY_RIGHTARROW;
        d.joywait = I_GetTime(d) + 2;
    end
    if bitand(ev.data1, 1)
        ch = E.KEY_ENTER;
        d.joywait = I_GetTime(d) + 5;
    end
    if bitand(ev.data1, 2)
        ch = E.KEY_BACKSPACE;
        d.joywait = I_GetTime(d) + 5;
    end
else
    if ev.type == E.ev_mouse && d.mousewait < I_GetTime(d)
        d.m_mousey = d.m_mousey + ev.data3;
        if d.m_mousey < d.m_lasty - 30
            ch = E.KEY_DOWNARROW;
            d.mousewait = I_GetTime(d) + 5;
            d.m_lasty = d.m_lasty - 30;
            d.m_mousey = d.m_lasty;
        elseif d.m_mousey > d.m_lasty + 30
            ch = E.KEY_UPARROW;
            d.mousewait = I_GetTime(d) + 5;
            d.m_lasty = d.m_lasty + 30;
            d.m_mousey = d.m_lasty;
        end

        d.m_mousex = d.m_mousex + ev.data2;
        if d.m_mousex < d.m_lastx - 30
            ch = E.KEY_LEFTARROW;
            d.mousewait = I_GetTime(d) + 5;
            d.m_lastx = d.m_lastx - 30;
            d.m_mousex = d.m_lastx;
        elseif d.m_mousex > d.m_lastx + 30
            ch = E.KEY_RIGHTARROW;
            d.mousewait = I_GetTime(d) + 5;
            d.m_lastx = d.m_lastx + 30;
            d.m_mousex = d.m_lastx;
        end

        if bitand(ev.data1, 1)
            ch = E.KEY_ENTER;
            d.mousewait = I_GetTime(d) + 15;
        end
        if bitand(ev.data1, 2)
            ch = E.KEY_BACKSPACE;
            d.mousewait = I_GetTime(d) + 15;
        end
    elseif ev.type == E.ev_keydown
        ch = ev.data1;
    end
end

eaten = false;
if ch == -1
    return;
end

% Save Game string input
if d.saveStringEnter
    switch ch
        case E.KEY_BACKSPACE
            if d.saveCharIndex > 0
                d.saveCharIndex = d.saveCharIndex - 1;
                s = d.savegamestrings{d.saveSlot + 1};
                d.savegamestrings{d.saveSlot + 1} = s(1:d.saveCharIndex);
            end
        case E.KEY_ESCAPE
            d.saveStringEnter = 0;
            d.savegamestrings{d.saveSlot + 1} = d.saveOldString;
        case E.KEY_ENTER
            d.saveStringEnter = 0;
            if ~isempty(d.savegamestrings{d.saveSlot + 1})
                M_DoSave(d, d.saveSlot);
            end
        otherwise
            if ch >= 97 && ch <= 122, ch = ch - 32; end   % toupper
            if ch == 32 || ~(ch - 33 < 0 || ch - 33 >= 63)
                if ch >= 32 && ch <= 127 && d.saveCharIndex < 23 ...
                        && M_StringWidth(d, d.savegamestrings{d.saveSlot + 1}) < 22 * 8
                    s = d.savegamestrings{d.saveSlot + 1};
                    d.savegamestrings{d.saveSlot + 1} = [s, char(ch)];
                    d.saveCharIndex = d.saveCharIndex + 1;
                end
            end
    end
    eaten = true;
    return;
end

% Take care of any messages that need input
if d.messageToPrint
    if d.messageNeedsInput && ~(ch == 32 || ch == double('n') || ch == double('y') || ch == E.KEY_ESCAPE)
        eaten = false;
        return;
    end
    d.menuactive = d.messageLastMenuActive;
    d.messageToPrint = 0;
    if ~isempty(d.messageRoutine)
        d.messageRoutine(d, ch);
    end
    d.menuactive = false;
    S_StartSound(d, 0, E.sfx_swtchx);
    eaten = true;
    return;
end

if d.devparm && ch == E.KEY_F1
    G_ScreenShot(d);
    eaten = true;
    return;
end

% F-Keys
if ~d.menuactive
    switch ch
        case E.KEY_MINUS                    % Screen size down
            if d.automapactive || d.chat_on
                eaten = false;
                return;
            end
            M_SizeDisplay(d, 0);
            S_StartSound(d, 0, E.sfx_stnmov);
            eaten = true;
            return;
        case E.KEY_EQUALS                   % Screen size up
            if d.automapactive || d.chat_on
                eaten = false;
                return;
            end
            M_SizeDisplay(d, 1);
            S_StartSound(d, 0, E.sfx_stnmov);
            eaten = true;
            return;
        case E.KEY_F1                       % Help key
            M_StartControlPanel(d);
            if strcmp(d.gamemode, 'retail')
                d.currentMenu = 'ReadDef2';
            else
                d.currentMenu = 'ReadDef1';
            end
            d.itemOn = 0;
            S_StartSound(d, 0, E.sfx_swtchn);
            eaten = true;
            return;
        case E.KEY_F2                       % Save
            M_StartControlPanel(d);
            S_StartSound(d, 0, E.sfx_swtchn);
            M_SaveGame(d, 0);
            eaten = true;
            return;
        case E.KEY_F3                       % Load
            M_StartControlPanel(d);
            S_StartSound(d, 0, E.sfx_swtchn);
            M_LoadGame(d, 0);
            eaten = true;
            return;
        case E.KEY_F4                       % Sound Volume
            M_StartControlPanel(d);
            d.currentMenu = 'SoundDef';
            d.itemOn = 0;                   % sfx_vol
            S_StartSound(d, 0, E.sfx_swtchn);
            eaten = true;
            return;
        case E.KEY_F5                       % Detail toggle
            M_ChangeDetail(d, 0);
            S_StartSound(d, 0, E.sfx_swtchn);
            eaten = true;
            return;
        case E.KEY_F6                       % Quicksave
            S_StartSound(d, 0, E.sfx_swtchn);
            M_QuickSave(d);
            eaten = true;
            return;
        case E.KEY_F7                       % End game
            S_StartSound(d, 0, E.sfx_swtchn);
            M_EndGame(d, 0);
            eaten = true;
            return;
        case E.KEY_F8                       % Toggle messages
            M_ChangeMessages(d, 0);
            S_StartSound(d, 0, E.sfx_swtchn);
            eaten = true;
            return;
        case E.KEY_F9                       % Quickload
            S_StartSound(d, 0, E.sfx_swtchn);
            M_QuickLoad(d);
            eaten = true;
            return;
        case E.KEY_F10                      % Quit DOOM
            S_StartSound(d, 0, E.sfx_swtchn);
            M_QuitDOOM(d, 0);
            eaten = true;
            return;
        case E.KEY_F11                      % gamma toggle
            d.usegamma = d.usegamma + 1;
            if d.usegamma > 4
                d.usegamma = 0;
            end
            if d.usegamma == 0
                d.pl_message{d.consoleplayer} = 'Gamma correction OFF';
            else
                d.pl_message{d.consoleplayer} = sprintf('Gamma correction level %d', d.usegamma);
            end
            pal = W_CacheLumpName(d, 'PLAYPAL');
            I_SetPalette(d, pal(1:768));
            eaten = true;
            return;
    end
end

% Pop-up menu?
if ~d.menuactive
    if ch == E.KEY_ESCAPE
        M_StartControlPanel(d);
        S_StartSound(d, 0, E.sfx_swtchn);
        eaten = true;
        return;
    end
    eaten = false;
    return;
end

% Keys usable within menu
m = d.menus.(d.currentMenu);
switch ch
    case E.KEY_DOWNARROW
        while true
            if d.itemOn + 1 > m.numitems - 1
                d.itemOn = 0;
            else
                d.itemOn = d.itemOn + 1;
            end
            S_StartSound(d, 0, E.sfx_pstop);
            if m.menuitems(d.itemOn + 1).status ~= -1, break; end
        end
        eaten = true;
        return;
    case E.KEY_UPARROW
        while true
            if ~d.itemOn
                d.itemOn = m.numitems - 1;
            else
                d.itemOn = d.itemOn - 1;
            end
            S_StartSound(d, 0, E.sfx_pstop);
            if m.menuitems(d.itemOn + 1).status ~= -1, break; end
        end
        eaten = true;
        return;
    case E.KEY_LEFTARROW
        it = m.menuitems(d.itemOn + 1);
        if ~isempty(it.routine) && it.status == 2
            S_StartSound(d, 0, E.sfx_stnmov);
            it.routine(d, 0);
        end
        eaten = true;
        return;
    case E.KEY_RIGHTARROW
        it = m.menuitems(d.itemOn + 1);
        if ~isempty(it.routine) && it.status == 2
            S_StartSound(d, 0, E.sfx_stnmov);
            it.routine(d, 1);
        end
        eaten = true;
        return;
    case E.KEY_ENTER
        it = m.menuitems(d.itemOn + 1);
        if ~isempty(it.routine) && it.status
            d.menus.(d.currentMenu).lastOn = d.itemOn;
            if it.status == 2
                it.routine(d, 1);           % right arrow
                S_StartSound(d, 0, E.sfx_stnmov);
            else
                it.routine(d, d.itemOn);
                S_StartSound(d, 0, E.sfx_pistol);
            end
        end
        eaten = true;
        return;
    case E.KEY_ESCAPE
        d.menus.(d.currentMenu).lastOn = d.itemOn;
        M_ClearMenus(d);
        S_StartSound(d, 0, E.sfx_swtchx);
        eaten = true;
        return;
    case E.KEY_BACKSPACE
        d.menus.(d.currentMenu).lastOn = d.itemOn;
        if ~isempty(m.prevMenu)
            d.currentMenu = m.prevMenu;
            d.itemOn = d.menus.(d.currentMenu).lastOn;
            S_StartSound(d, 0, E.sfx_swtchn);
        end
        eaten = true;
        return;
    otherwise
        for i = d.itemOn + 1 : m.numitems - 1
            if m.menuitems(i + 1).alphaKey == ch
                d.itemOn = i;
                S_StartSound(d, 0, E.sfx_pstop);
                eaten = true;
                return;
            end
        end
        for i = 0:d.itemOn
            if m.menuitems(i + 1).alphaKey == ch
                d.itemOn = i;
                S_StartSound(d, 0, E.sfx_pstop);
                eaten = true;
                return;
            end
        end
end
eaten = false;
end
