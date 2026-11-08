function playing = I_QrySongPlaying(d, ~)
%I_QRYSONGPLAYING  Whether the song is playing. Always false with no music device.
playing = false;
if ~d.mus_on, return; end
try
    playing = d.mus_sequencer.isRunning();
catch
    d.mus_on = false;                       % a lost device must not stop the game
end
end
