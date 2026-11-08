function I_PlaySong(d, ~, looping)
%I_PLAYSONG  Plays the registered song, in Java's own thread.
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
