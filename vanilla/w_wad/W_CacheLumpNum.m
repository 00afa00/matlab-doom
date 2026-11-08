function b = W_CacheLumpNum(d, n)
%W_CACHELUMPNUM  The bytes of a lump, as a uint8 column.
b = d.wad_bytes(d.lump_pos(n) + 1 : d.lump_pos(n) + d.lump_size(n));
end
