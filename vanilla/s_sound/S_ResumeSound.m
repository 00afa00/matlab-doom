function S_ResumeSound(d)
%S_RESUMESOUND  Resumes the music after game PAUSE.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.mus_playing && d.mus_paused
    I_ResumeSong(d, d.mus_handle(d.mus_playing + 1));
    d.mus_paused = false;
end
end
