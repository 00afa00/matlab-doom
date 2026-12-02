function S_SetMusicVolume(d, volume)
%S_SETMUSICVOLUME  Sets the music volume.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if volume < 0 || volume > 127
    I_Error('Attempt to set music volume at %d', volume);
end

I_SetMusicVolume(d, 127);
I_SetMusicVolume(d, volume);
d.snd_MusicVolume = volume;
end
