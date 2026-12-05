function I_PlaySong(d, ~, looping)
%I_PLAYSONG  Plays the registered song, in Java's own thread.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.snd_capture
    if ~isempty(d.mus_midi), d.mus_log(end + 1, :) = {d.frameCounter, 'play', {d.mus_midi, looping}}; end
    return;
end
if ~d.mus_on || isempty(d.mus_sequence), return; end
try
    d.mus_sequencer.setSequence(d.mus_sequence);
    d.mus_sequencer.setTickPosition(0);
    if looping
        d.mus_sequencer.setLoopCount(int32(-1));    % -1 is LOOP_CONTINUOUSLY
    else
        d.mus_sequencer.setLoopCount(int32(0));
    end
    d.mus_sequencer.start();
catch err
    fprintf('No music: %s\n', strtok(err.message, newline));
end
end
