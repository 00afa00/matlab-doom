function I_StopSong(d, ~)
%I_STOPSONG  Stops the song.
if ~d.mus_on, return; end
try
    d.mus_sequencer.stop();
catch
    d.mus_on = false;                       % a lost device must not stop the game
end
end
