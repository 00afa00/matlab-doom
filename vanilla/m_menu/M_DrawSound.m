function M_DrawSound(d)
%M_DRAWSOUND  Change Sfx & Music volumes.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

V_DrawPatchDirect(d, 60, 38, 0, 'M_SVOL');
m = d.menus.SoundDef;
M_DrawThermo(d, m.x, m.y + 16 * (0 + 1), 16, d.snd_SfxVolume);
M_DrawThermo(d, m.x, m.y + 16 * (2 + 1), 16, d.snd_MusicVolume);
end
