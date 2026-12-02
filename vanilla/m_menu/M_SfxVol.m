function M_SfxVol(d, choice)
%M_SFXVOL  Sound effects volume.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

switch choice
    case 0
        if d.snd_SfxVolume
            d.snd_SfxVolume = d.snd_SfxVolume - 1;
        end
    case 1
        if d.snd_SfxVolume < 15
            d.snd_SfxVolume = d.snd_SfxVolume + 1;
        end
end
S_SetSfxVolume(d, d.snd_SfxVolume);
end
