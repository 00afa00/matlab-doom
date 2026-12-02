function rc = xlatekey(d, ev)
%XLATEKEY  A MATLAB key event as Doom's key code, as C's xlatekey does. 0 for a key with no code.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
key = ev.Key;
switch key
    case 'leftarrow',  rc = E.KEY_LEFTARROW;
    case 'rightarrow', rc = E.KEY_RIGHTARROW;
    case 'downarrow',  rc = E.KEY_DOWNARROW;
    case 'uparrow',    rc = E.KEY_UPARROW;
    case 'escape',     rc = E.KEY_ESCAPE;
    case 'return',     rc = E.KEY_ENTER;
    case 'tab',        rc = E.KEY_TAB;
    case 'f1',         rc = E.KEY_F1;
    case 'f2',         rc = E.KEY_F2;
    case 'f3',         rc = E.KEY_F3;
    case 'f4',         rc = E.KEY_F4;
    case 'f5',         rc = E.KEY_F5;
    case 'f6',         rc = E.KEY_F6;
    case 'f7',         rc = E.KEY_F7;
    case 'f8',         rc = E.KEY_F8;
    case 'f9',         rc = E.KEY_F9;
    case 'f10',        rc = E.KEY_F10;
    case 'f11',        rc = E.KEY_F11;
    case 'f12',        rc = E.KEY_F12;
    case {'backspace', 'delete'}, rc = E.KEY_BACKSPACE;
    case 'pause',      rc = E.KEY_PAUSE;
    case {'equal', 'add'}, rc = E.KEY_EQUALS;       % and the keypad's plus, for the same use
    case {'hyphen', 'subtract'}, rc = E.KEY_MINUS;
    case 'shift',      rc = E.KEY_RSHIFT;
    case 'control',    rc = E.KEY_RCTRL;
    case 'alt',        rc = E.KEY_RALT;
    case 'space',      rc = 32;
    case 'comma',      rc = 44;
    case 'period',     rc = 46;
    case 'slash',      rc = 47;
    case 'semicolon',  rc = 59;
    case 'quote',      rc = 39;
    case 'backslash',  rc = 92;
    case 'backquote',  rc = 96;
    case 'leftbracket', rc = 91;
    case 'rightbracket', rc = 93;
    otherwise
        rc = 0;
        if numel(key) == 1 && key >= ' ' && key <= '~'
            % Shift + digit can arrive as its symbol. C gets the unshifted key, and the key's
            % release has to give the same code as its press, whichever key is let go first.
            k = find(key == '!@#$%^&*()', 1);
            if ~isempty(k), key = '1234567890'; key = key(k); end
            rc = double(lower(key));
        elseif numel(key) == 7 && startsWith(key, 'numpad')
            rc = double(key(7));
        end
end
end
