function I_StopSound(d, handle)
%I_STOPSOUND  Stops the sound with this handle, if it is playing.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.snd_on, return; end
d.mix_active(d.mix_handle == handle) = false;
end
