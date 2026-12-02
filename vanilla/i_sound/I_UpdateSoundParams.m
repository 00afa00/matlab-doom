function I_UpdateSoundParams(d, handle, vol, sep, ~)
%I_UPDATESOUNDPARAMS  New volume and separation for a playing sound. S_UpdateSounds passes the
%   sound's base pitch here, so its pitch stays as set when it started, with its random part.
%   Linux Doom left this unused, so its sounds did not follow the player. DOS Doom's did.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.snd_on, return; end
slot = find(d.mix_active & d.mix_handle == handle, 1);
if isempty(slot), return; end
[d.mix_lv(slot), d.mix_rv(slot)] = I_SoundVolumes(vol, sep);
end
