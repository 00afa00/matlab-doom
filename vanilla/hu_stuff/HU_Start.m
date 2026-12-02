function HU_Start(d)
%HU_START  Wake up the heads-up text for a level.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

HU_FONTSTART = 33;      % '!'
HU_MSGX = 0;
HU_MSGY = 0;
HU_MSGHEIGHT = 1;
HU_TITLEX = 0;
if isempty(d.hu_font)
    if isempty(d.patchcache), V_Init(d); end
    HU_Init(d);     % a test of the game logic alone has no D_DoomMain to do this
end
h = d.hu_fontheight;

if d.headsupactive
    HU_Stop(d);
end

d.hu_plr = d.consoleplayer;
d.message_on = false;
d.message_dontfuckwithme = false;
d.message_nottobefuckedwith = false;
d.chat_on = false;

% create the message widget
d.w_message = HUlib_initSText(d, HU_MSGX, HU_MSGY, HU_MSGHEIGHT, d.hu_font, HU_FONTSTART, @(d) d.message_on);

% create the map title widget
d.w_title = HUlib_initTextLine(d, HU_TITLEX, 167 - h, d.hu_font, HU_FONTSTART);

switch d.gamemode
    case {'shareware', 'registered', 'retail'}
        s = d.mapnames{(d.gameepisode - 1) * 9 + d.gamemap};
    otherwise
        if d.gamemap <= numel(d.mapnames2)
            s = d.mapnames2{d.gamemap};
        else
            s = '';     % C reads past the end of its table
        end
end

for k = 1:numel(s)
    d.w_title = HUlib_addCharToTextLine(d, d.w_title, s(k));
end

% create the chat widget
d.w_chat = HUlib_initIText(d, HU_MSGX, HU_MSGY + HU_MSGHEIGHT * (h + 1), d.hu_font, HU_FONTSTART, @(d) d.chat_on);

% create the inputbuffer widgets
buffer = HUlib_initIText(d, 0, 0, [], 0, @(d) d.always_off);
d.w_inputbuffer = repmat(buffer, 1, 4);

d.headsupactive = true;
end
