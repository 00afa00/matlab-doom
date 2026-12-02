function M_ReadSaveStrings(d)
%M_READSAVESTRINGS  Read the strings from the savegame files.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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
