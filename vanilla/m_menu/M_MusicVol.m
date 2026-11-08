function M_MusicVol(d, choice)
%M_MUSICVOL  Music volume.
switch choice
    case 0
        if d.snd_MusicVolume
            d.snd_MusicVolume = d.snd_MusicVolume - 1;
        end
    case 1
        if d.snd_MusicVolume < 15
            d.snd_MusicVolume = d.snd_MusicVolume + 1;
        end
end
S_SetMusicVolume(d, d.snd_MusicVolume);
end
