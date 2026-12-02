function S_SetSfxVolume(d, volume)
%S_SETSFXVOLUME  Sets the sound effects volume.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if volume < 0 || volume > 127
    I_Error('Attempt to set sfx volume at %d', volume);
end

d.snd_SfxVolume = volume;
end
