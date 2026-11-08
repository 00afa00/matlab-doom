function S_StartSound(d, origin, sfx_id)
%S_STARTSOUND  Starts a sound from an origin at the sfx volume. See S_StartSoundAtVolume.
S_StartSoundAtVolume(d, origin, sfx_id, d.snd_SfxVolume);
end
