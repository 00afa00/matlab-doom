function I_InitMusic(d)
%I_INITMUSIC  Opens a sequencer connected to Java's software synthesizer.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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
