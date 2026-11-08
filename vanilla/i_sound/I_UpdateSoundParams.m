function I_UpdateSoundParams(d, handle, vol, sep, ~)
%I_UPDATESOUNDPARAMS  New volume and separation for a playing sound. S_UpdateSounds passes the
%   sound's base pitch here, so its pitch stays as set when it started, with its random part.
%   Linux Doom left this unused, so its sounds did not follow the player. DOS Doom's did.
if ~d.snd_on, return; end
slot = find(d.mix_active & d.mix_handle == handle, 1);
if isempty(slot), return; end
[d.mix_lv(slot), d.mix_rv(slot)] = I_SoundVolumes(vol, sep);
end
