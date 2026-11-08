function M_DrawSound(d)
%M_DRAWSOUND  Change Sfx & Music volumes.
V_DrawPatchDirect(d, 60, 38, 0, 'M_SVOL');
m = d.menus.SoundDef;
M_DrawThermo(d, m.x, m.y + 16 * (0 + 1), 16, d.snd_SfxVolume);
M_DrawThermo(d, m.x, m.y + 16 * (2 + 1), 16, d.snd_MusicVolume);
end
