function M_DrawLoad(d)
%M_DRAWLOAD  The load game page.
V_DrawPatchDirect(d, 72, 28, 0, 'M_LOADG');
m = d.menus.LoadDef;
for i = 0:5
    M_DrawSaveLoadBorder(d, m.x, m.y + 16 * i);
    M_WriteText(d, m.x, m.y + 16 * i, d.savegamestrings{i + 1});
end
end
