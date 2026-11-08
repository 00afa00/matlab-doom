function [it, eaten] = HUlib_keyInIText(d, it, ch)
%HULIB_KEYINITEXT  Wrapper for handling general keyed input. Says if it ate the key.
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
