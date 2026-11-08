function M_ReadSaveStrings(d)
%M_READSAVESTRINGS  Read the strings from the savegame files.
for i = 0:5
    fid = fopen(G_SaveName(d, i), 'rb');
    if fid < 0
        d.savegamestrings{i + 1} = 'empty slot';
        d.menus.LoadDef.menuitems(i + 1).status = 0;
        continue;
    end
    raw = fread(fid, 24, '*uint8')';
    fclose(fid);
    z = find(raw == 0, 1);
    if ~isempty(z), raw = raw(1:z - 1); end
    d.savegamestrings{i + 1} = char(raw);
    d.menus.LoadDef.menuitems(i + 1).status = 1;
end
end
