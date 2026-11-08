function p = W_PatchHeader(d, name)
%W_PATCHHEADER  A picture's lump number and its header: width, height, leftoffset, topoffset.
if ischar(name)
    n = W_GetNumForName(d, name);
else
    n = name;
end
b = d.wad_bytes(d.lump_pos(n) + 1 : d.lump_pos(n) + 8);
v = double(typecast(b, 'int16'));
p = struct('lump', n, 'width', v(1), 'height', v(2), 'leftoffset', v(3), 'topoffset', v(4));
end
