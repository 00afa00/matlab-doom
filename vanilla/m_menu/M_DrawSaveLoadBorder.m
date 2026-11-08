function M_DrawSaveLoadBorder(d, x, y)
%M_DRAWSAVELOADBORDER  Draw border for the savegame description.
V_DrawPatchDirect(d, x - 8, y + 7, 0, 'M_LSLEFT');
for i = 1:24
    V_DrawPatchDirect(d, x, y + 7, 0, 'M_LSCNTR');
    x = x + 8;
end
V_DrawPatchDirect(d, x, y + 7, 0, 'M_LSRGHT');
end
