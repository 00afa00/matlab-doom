function n = R_TextureNumForName(d, name)
%R_TEXTURENUMFORNAME  A texture's number, as in C. "-" is texture 0, meaning none.
if ~isempty(name) && name(1) == '-'
    n = 0;
    return;
end
name = upper(name);
assert(isKey(d.texture_index, name), 'R_TextureNumForName:missing', ...
    'R_TextureNumForName: %s not found', name);
n = d.texture_index(name);
end
