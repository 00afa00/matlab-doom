function S_PauseSound(d)
%S_PAUSESOUND  Stops the music during game PAUSE.
if d.mus_playing && ~d.mus_paused
    I_PauseSong(d, d.mus_handle(d.mus_playing + 1));
    d.mus_paused = true;
end
end
