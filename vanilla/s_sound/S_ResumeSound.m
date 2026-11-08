function S_ResumeSound(d)
%S_RESUMESOUND  Resumes the music after game PAUSE.
if d.mus_playing && d.mus_paused
    I_ResumeSong(d, d.mus_handle(d.mus_playing + 1));
    d.mus_paused = false;
end
end
