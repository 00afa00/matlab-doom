function it = HUlib_delCharFromIText(d, it)
%HULIB_DELCHARFROMITEXT  Delete a character, keeping to the left margin.
if it.l.len ~= it.lm
    it.l = HUlib_delCharFromTextLine(d, it.l);
end
end
