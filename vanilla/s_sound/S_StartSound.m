function S_StartSound(d, origin, sfx_id)
%S_STARTSOUND  Starts a sound from an origin at the sfx volume. See S_StartSoundAtVolume.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

S_StartSoundAtVolume(d, origin, sfx_id, d.snd_SfxVolume);
end
