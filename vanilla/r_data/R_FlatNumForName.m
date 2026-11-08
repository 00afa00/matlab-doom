function n = R_FlatNumForName(d, name)
%R_FLATNUMFORNAME  A flat's number, counted from the first flat as in C.
lump = W_CheckNumForName(d, name);
assert(lump > 0, 'R_FlatNumForName:missing', 'R_FlatNumForName: %s not found', name);
n = lump - d.firstflat;
end
