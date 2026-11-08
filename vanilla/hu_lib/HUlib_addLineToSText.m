function s = HUlib_addLineToSText(d, s)
%HULIB_ADDLINETOSTEXT  Move on to a new, clear line.
s.cl = s.cl + 1;
if s.cl == s.h
    s.cl = 0;
end
s.l(s.cl + 1) = HUlib_clearTextLine(d, s.l(s.cl + 1));

% everything needs updating
for i = 1:s.h
    s.l(i).needsupdate = 4;
end
end
