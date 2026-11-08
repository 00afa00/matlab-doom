function M_SfxVol(d, choice)
%M_SFXVOL  Sound effects volume.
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
