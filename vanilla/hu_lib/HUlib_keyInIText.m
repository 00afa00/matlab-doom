function [it, eaten] = HUlib_keyInIText(d, it, ch)
%HULIB_KEYINITEXT  Wrapper for handling general keyed input. Says if it ate the key.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

KEY_ENTER = 13;
KEY_BACKSPACE = 127;
ch = mod(ch, 256);      % unsigned char
eaten = true;
if ch >= 32 && ch <= 95     % ' ' to '_'
    it.l = HUlib_addCharToTextLine(d, it.l, ch);
elseif ch == KEY_BACKSPACE
    it = HUlib_delCharFromIText(d, it);
elseif ch ~= KEY_ENTER
    eaten = false;      % did not eat key
end
end
