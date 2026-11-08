function I_ShutdownMusic(d)
%I_SHUTDOWNMUSIC  Closes the sequencer and synthesizer. Safe to call at any time, and more than once.
d.mus_on = false;
d.mus_sequence = [];
sequencer = d.mus_sequencer;
synth = d.mus_synth;
d.mus_sequencer = [];
d.mus_synth = [];
try
    if ~isempty(sequencer)
        sequencer.stop();
        sequencer.close();
    end
catch
    % Go on to close the synthesizer.
end
try
    if ~isempty(synth), synth.close(); end
catch
    % Nothing more can be done.
end
end
