function S_SetMusicVolume(d, volume)
%S_SETMUSICVOLUME  Sets the music volume.
if volume < 0 || volume > 127
    I_Error('Attempt to set music volume at %d', volume);
end

I_SetMusicVolume(d, 127);
I_SetMusicVolume(d, volume);
d.snd_MusicVolume = volume;
end
