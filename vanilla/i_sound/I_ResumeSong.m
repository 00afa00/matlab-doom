function I_ResumeSong(d, ~)
%I_RESUMESONG  Goes on with the song from where it was paused.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.snd_capture
    d.mus_log(end + 1, :) = {d.frameCounter, 'resume', []};
    return;
end
if ~d.mus_on || isempty(d.mus_sequence), return; end
try
    d.mus_sequencer.start();
catch
    d.mus_on = false;                       % a lost device must not stop the game
end
end
