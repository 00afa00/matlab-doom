function eatkey = HU_Responder(d, ev)
%HU_RESPONDER  Keys for the message line and chat. Returns a logical, true if it ate the key.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

ev_keydown = 0;
KEY_RSHIFT = 182;       % 0x80 + 0x36
KEY_RALT = 184;         % 0x80 + 0x38, and KEY_LALT is the same
KEY_ENTER = 13;
KEY_ESCAPE = 27;
HU_MSGREFRESH = KEY_ENTER;
HU_INPUTTOGGLE = 116;   % 't'
HU_BROADCAST = 5;
HU_MSGTIMEOUT = 140;    % 4 * TICRATE
destination_keys = [103 105 98 114];    % HUSTR_KEYGREEN, INDIGO, BROWN, RED: g i b r

eatkey = false;

numplayers = sum(d.playeringame);

if ev.data1 == KEY_RSHIFT
    d.hu_shiftdown = ev.type == ev_keydown;
    return;
elseif ev.data1 == KEY_RALT
    d.hu_altdown = ev.type == ev_keydown;
    return;
end

if ev.type ~= ev_keydown
    return;
end

S = dstrings();
if ~d.chat_on
    if ev.data1 == HU_MSGREFRESH
        d.message_on = true;
        d.message_counter = HU_MSGTIMEOUT;
        eatkey = true;
    elseif d.netgame && ev.data1 == HU_INPUTTOGGLE
        eatkey = true;
        d.chat_on = true;
        d.w_chat = HUlib_resetIText(d, d.w_chat);
        HU_queueChatChar(d, HU_BROADCAST);
    elseif d.netgame && numplayers > 2
        for i = 1:4
            if ev.data1 == destination_keys(i)
                if d.playeringame(i) && i ~= d.consoleplayer
                    eatkey = true;
                    d.chat_on = true;
                    d.w_chat = HUlib_resetIText(d, d.w_chat);
                    HU_queueChatChar(d, i);
                    break;
                elseif i == d.consoleplayer
                    d.hu_num_nobrainers = d.hu_num_nobrainers + 1;
                    if d.hu_num_nobrainers < 3
                        d.pl_message{d.hu_plr} = S.HUSTR_TALKTOSELF1;
                    elseif d.hu_num_nobrainers < 6
                        d.pl_message{d.hu_plr} = S.HUSTR_TALKTOSELF2;
                    elseif d.hu_num_nobrainers < 9
                        d.pl_message{d.hu_plr} = S.HUSTR_TALKTOSELF3;
                    elseif d.hu_num_nobrainers < 32
                        d.pl_message{d.hu_plr} = S.HUSTR_TALKTOSELF4;
                    else
                        d.pl_message{d.hu_plr} = S.HUSTR_TALKTOSELF5;
                    end
                end
            end
        end
    end
else
    c = mod(ev.data1, 256);     % unsigned char
    % send a macro
    if d.hu_altdown
        c = mod(c - 48, 256);   % '0'
        if c > 9
            return;
        end
        macromessage = d.chat_macros{c + 1};

        % kill last message with a '\n'
        HU_queueChatChar(d, KEY_ENTER);     % DEBUG!!!

        % send the macro message
        for k = 1:numel(macromessage)
            HU_queueChatChar(d, double(macromessage(k)));
        end
        HU_queueChatChar(d, KEY_ENTER);

        % leave chat mode and notify that it was sent
        d.chat_on = false;
        d.hu_lastmessage = d.chat_macros{c + 1};
        d.pl_message{d.hu_plr} = d.hu_lastmessage;
        eatkey = true;
    else
        % hu_stuff.c tests the enum constant french, which is 1, so this always happens.
        c = ForeignTranslation(c);
        if (d.hu_shiftdown || (c >= 97 && c <= 122)) && c < 128
            c = d.shiftxform(c + 1);    % at 128 and above C reads past its table
        end
        [d.w_chat, eatkey] = HUlib_keyInIText(d, d.w_chat, c);
        if eatkey
            HU_queueChatChar(d, c);
        end
        if c == KEY_ENTER
            d.chat_on = false;
            if d.w_chat.l.len ~= 0
                d.hu_lastmessage = char(d.w_chat.l.l);
                d.pl_message{d.hu_plr} = d.hu_lastmessage;
            end
        elseif c == KEY_ESCAPE
            d.chat_on = false;
        end
    end
end
end

function c = ForeignTranslation(ch)
if ch < 128
    frenchKeyMap = [0:31, double([' !"#$%&%()*+;-:!0123456789:M<=>?' ...
        '@QBCDEFGHIJKL,NOPARSTUVZXYW^\$^_@QBCDEFGHIJKL,NOPARSTUVZXYW^\$^']), 127];
    c = frenchKeyMap(ch + 1);
else
    c = ch;
end
end
