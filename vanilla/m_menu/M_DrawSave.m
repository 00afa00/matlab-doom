function M_DrawSave(d)
%M_DRAWSAVE  The save game page.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

V_DrawPatchDirect(d, 72, 28, 0, 'M_SAVEG');
m = d.menus.LoadDef;
for i = 0:5
    M_DrawSaveLoadBorder(d, m.x, m.y + 16 * i);
    M_WriteText(d, m.x, m.y + 16 * i, d.savegamestrings{i + 1});
end
if d.saveStringEnter
    i = M_StringWidth(d, d.savegamestrings{d.saveSlot + 1});
    M_WriteText(d, m.x + i, m.y + 16 * d.saveSlot, '_');
end
end
