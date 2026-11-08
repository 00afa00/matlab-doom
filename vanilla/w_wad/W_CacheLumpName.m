function b = W_CacheLumpName(d, name)
%W_CACHELUMPNAME  The bytes of a lump, by name.
b = W_CacheLumpNum(d, W_GetNumForName(d, name));
end
