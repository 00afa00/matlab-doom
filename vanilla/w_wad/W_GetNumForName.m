function n = W_GetNumForName(d, name)
%W_GETNUMFORNAME  A lump's number. It is an error if the WAD has none of that name.
n = W_CheckNumForName(d, name);
assert(n > 0, 'W_GetNumForName:missing', 'W_GetNumForName: %s not found!', name);
end
