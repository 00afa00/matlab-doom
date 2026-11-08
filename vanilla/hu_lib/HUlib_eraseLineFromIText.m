function it = HUlib_eraseLineFromIText(d, it)
%HULIB_ERASELINEFROMITEXT  Delete all characters after the left margin.
while it.lm ~= it.l.len
    it.l = HUlib_delCharFromTextLine(d, it.l);
end
end
