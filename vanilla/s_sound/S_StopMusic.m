function S_StopMusic(d)
%S_STOPMUSIC  Stops the music being played, if any.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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
