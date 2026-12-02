function HU_Ticker(d)
%HU_TICKER  The heads-up display's tic: message timer, new messages, incoming chat.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

HU_MSGTIMEOUT = 140;    % 4 * TICRATE
HU_BROADCAST = 5;
KEY_ENTER = 13;

% tick down message counter if message is up
if d.message_counter ~= 0
    d.message_counter = d.message_counter - 1;
    if d.message_counter == 0
        d.message_on = false;
        d.message_nottobefuckedwith = false;
    end
end

if d.showMessages || d.message_dontfuckwithme
    % display message if necessary. C's NULL is the empty string.
    msg = d.pl_message{d.hu_plr};
    if ~isempty(msg) && (~d.message_nottobefuckedwith || d.message_dontfuckwithme)
        d.w_message = HUlib_addMessageToSText(d, d.w_message, '', msg);
        d.pl_message{d.hu_plr} = '';
        d.message_on = true;
        d.message_counter = HU_MSGTIMEOUT;
        d.message_nottobefuckedwith = d.message_dontfuckwithme;
        d.message_dontfuckwithme = false;
    end
end

% check for incoming chat characters
if d.netgame
    for i = 1:4
        if ~d.playeringame(i)
            continue;
        end
        c = d.cmd_chatchar(i);
        if i ~= d.consoleplayer && c ~= 0
            if c <= HU_BROADCAST
                d.chat_dest(i) = c;
            else
                if c >= 97 && c <= 122      % 'a' to 'z'
                    c = d.shiftxform(c + 1);
                end
                [d.w_inputbuffer(i), rc] = HUlib_keyInIText(d, d.w_inputbuffer(i), c);
                if rc && c == KEY_ENTER
                    if d.w_inputbuffer(i).l.len ~= 0 ...
                            && (d.chat_dest(i) == d.consoleplayer || d.chat_dest(i) == HU_BROADCAST)
                        d.w_message = HUlib_addMessageToSText(d, d.w_message, d.player_names{i}, ...
                            char(d.w_inputbuffer(i).l.l));

                        d.message_nottobefuckedwith = true;
                        d.message_on = true;
                        d.message_counter = HU_MSGTIMEOUT;
                        if strcmp(d.gamemode, 'commercial')
                            S_StartSound(d, 0, d.E.sfx_radio);
                        else
                            S_StartSound(d, 0, d.E.sfx_tink);
                        end
                    end
                    d.w_inputbuffer(i) = HUlib_resetIText(d, d.w_inputbuffer(i));
                end
            end
            d.cmd_chatchar(i) = 0;
        end
    end
end
end
