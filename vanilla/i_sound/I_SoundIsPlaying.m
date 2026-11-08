function playing = I_SoundIsPlaying(d, handle)
%I_SOUNDISPLAYING  Whether the sound is still in the mixer. Always 0 with a fake clock, as in the
%   reference program, and with no sound device.
if d.fakeclock || ~d.snd_on
    playing = false;
else
    playing = any(d.mix_active & d.mix_handle == handle);
end
end
