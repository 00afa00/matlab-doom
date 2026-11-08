function I_InitMusic(d)
%I_INITMUSIC  Opens a sequencer connected to Java's software synthesizer.
d.mus_on = false;
if d.fakeclock || ~usejava('jvm'), return; end
try
    d.mus_synth = javax.sound.midi.MidiSystem.getSynthesizer();
    d.mus_synth.open();
    d.mus_sequencer = javax.sound.midi.MidiSystem.getSequencer(false);
    d.mus_sequencer.open();
    d.mus_sequencer.getTransmitter().setReceiver(d.mus_synth.getReceiver());
    d.mus_on = true;
    I_SetMusicVolume(d, d.snd_MusicVolume);
catch err
    fprintf('No music: %s\n', strtok(err.message, newline));
    I_ShutdownMusic(d);
end
end
