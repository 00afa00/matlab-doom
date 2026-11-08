function it = HUlib_addPrefixToIText(d, it, str)
%HULIB_ADDPREFIXTOITEXT  Add text which deletion may not touch.
for k = 1:numel(str)
    it.l = HUlib_addCharToTextLine(d, it.l, str(k));
end
it.lm = it.l.len;
end
