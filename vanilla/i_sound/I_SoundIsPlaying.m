function playing = I_SoundIsPlaying(d, handle)
%I_SOUNDISPLAYING  Whether the sound is still in the mixer. Always 0 with a fake clock, as in the
%   reference program, and with no sound device.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if (d.fakeclock && ~d.snd_capture) || ~d.snd_on
    playing = false;
else
    playing = any(d.mix_active & d.mix_handle == handle);
end
end
