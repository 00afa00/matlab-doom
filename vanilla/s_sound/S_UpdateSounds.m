function S_UpdateSounds(d, listener)
%S_UPDATESOUNDS  Moves positional sounds, and frees channels whose sound has stopped.
for cnum = 1:d.numChannels
    sfx = d.ch_sfx(cnum);

    if sfx
        if I_SoundIsPlaying(d, d.ch_handle(cnum))
            % Initialize parameters.
            volume = d.snd_SfxVolume;
            pitch = 128;
            sep = 128;

            if d.sfx_link(sfx + 1)
                pitch = d.sfx_pitch(sfx + 1);
                volume = volume + d.sfx_volume(sfx + 1);
                if volume < 1
                    S_StopChannel(d, cnum);
                    continue;
                elseif volume > d.snd_SfxVolume
                    volume = d.snd_SfxVolume;
                end
            end

            % Check non-local sounds for distance clipping or modify their params.
            origin = d.ch_origin(cnum);
            if origin ~= 0 && listener ~= origin
                [audible, volume, sep, pitch] = S_AdjustSoundParams(d, listener, origin, volume, sep, pitch);

                if ~audible
                    S_StopChannel(d, cnum);
                else
                    I_UpdateSoundParams(d, d.ch_handle(cnum), volume, sep, pitch);
                end
            end
        else
            % If channel is allocated but sound has stopped, free it.
            S_StopChannel(d, cnum);
        end
    end
end
end
