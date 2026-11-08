function n = R_CheckTextureNumForName(d, name)
%R_CHECKTEXTURENUMFORNAME  A texture's number, or -1 if there is none of that name.
if ~isempty(name) && name(1) == '-'
    n = 0;
    return;
end
name = upper(name);
if isKey(d.texture_index, name)
    n = d.texture_index(name);
else
    n = -1;
end
end
