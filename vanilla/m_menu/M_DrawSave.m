function M_DrawSave(d)
%M_DRAWSAVE  The save game page.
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
