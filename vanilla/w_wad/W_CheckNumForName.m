function n = W_CheckNumForName(d, name)
%W_CHECKNUMFORNAME  A lump's number, or -1 if the WAD has none of that name.
name = upper(name);
if isKey(d.lump_index, name)
    n = d.lump_index(name);
else
    n = -1;
end
end
