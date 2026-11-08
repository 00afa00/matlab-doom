function pos = R_GetColumn(d, tex, col)
%R_GETCOLUMN  Where a texture column's bytes start: an offset in d.rpool, 0-based.
w = d.texturewidthmask(tex + 1) + 1;
col = col - w * floor(col / w);
c = d.texturecolpos{tex + 1};
pos = c(col + 1);
end
