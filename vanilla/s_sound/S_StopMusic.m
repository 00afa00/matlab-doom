function S_StopMusic(d)
%S_STOPMUSIC  Stops the music being played, if any.
if d.mus_playing
    handle = d.mus_handle(d.mus_playing + 1);
    if d.mus_paused
        I_ResumeSong(d, handle);
    end

    I_StopSong(d, handle);
    I_UnRegisterSong(d, handle);

    d.mus_playing = 0;
end
end
