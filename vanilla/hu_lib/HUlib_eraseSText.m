function s = HUlib_eraseSText(d, s)
%HULIB_ERASESTEXT  Erase the lines. When the widget was just turned off, they all need it.
on = s.on(d);
for i = 1:s.h
    if s.laston && ~on
        s.l(i).needsupdate = 4;
    end
    s.l(i) = HUlib_eraseTextLine(d, s.l(i));
end
s.laston = on;
end
