function I_PauseSong(d, ~)
%I_PAUSESONG  Pauses the song. The sequencer keeps its place.
if ~d.mus_on || isempty(d.mus_sequence), return; end
try
    d.mus_sequencer.stop();
catch
    d.mus_on = false;                       % a lost device must not stop the game
end
end
