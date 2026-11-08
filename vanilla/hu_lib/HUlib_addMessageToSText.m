function s = HUlib_addMessageToSText(d, s, prefix, msg)
%HULIB_ADDMESSAGETOSTEXT  A new line with a prefix, which may be empty, and a message.
s = HUlib_addLineToSText(d, s);
t = s.l(s.cl + 1);
for k = 1:numel(prefix)
    t = HUlib_addCharToTextLine(d, t, prefix(k));
end
for k = 1:numel(msg)
    t = HUlib_addCharToTextLine(d, t, msg(k));
end
s.l(s.cl + 1) = t;
end
