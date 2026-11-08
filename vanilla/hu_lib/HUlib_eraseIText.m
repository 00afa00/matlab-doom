function it = HUlib_eraseIText(d, it)
%HULIB_ERASEITEXT  Erase the line. When the widget was just turned off, it needs it.
on = it.on(d);
if it.laston && ~on
    it.l.needsupdate = 4;
end
it.l = HUlib_eraseTextLine(d, it.l);
it.laston = on;
end
