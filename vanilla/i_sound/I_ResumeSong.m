function I_ResumeSong(d, ~)
%I_RESUMESONG  Goes on with the song from where it was paused.
if ~d.mus_on || isempty(d.mus_sequence), return; end
try
    d.mus_sequencer.start();
catch
    d.mus_on = false;                       % a lost device must not stop the game
end
end
