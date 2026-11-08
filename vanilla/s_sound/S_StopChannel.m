function S_StopChannel(d, cnum)
%S_STOPCHANNEL  Frees a channel, with cnum from 1 to numChannels.
sfx = d.ch_sfx(cnum);
if sfx
    % Stop the sound playing.
    if I_SoundIsPlaying(d, d.ch_handle(cnum))
        I_StopSound(d, d.ch_handle(cnum));
    end

    % Degrade usefulness of sound data.
    d.sfx_usefulness(sfx + 1) = d.sfx_usefulness(sfx + 1) - 1;

    d.ch_sfx(cnum) = 0;
end
end
