function S_SetSfxVolume(d, volume)
%S_SETSFXVOLUME  Sets the sound effects volume.
if volume < 0 || volume > 127
    I_Error('Attempt to set sfx volume at %d', volume);
end

d.snd_SfxVolume = volume;
end
