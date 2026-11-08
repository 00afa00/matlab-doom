function I_SetMusicVolume(d, volume)
%I_SETMUSICVOLUME  The menu's 0 to 15, sent to the synthesizer as MIDI's Master Volume.
%   A song sets its channels' own volumes all the time, so those cannot be used for this.
if ~d.mus_on, return; end
level = round(min(volume, 15) / 15 * 16383);
sysex = int8([-16 127 127 4 1 mod(level, 128) floor(level / 128) -9]);  % F0 7F 7F 04 01 lsb msb F7
try
    msg = javax.sound.midi.SysexMessage();
    msg.setMessage(sysex, int32(numel(sysex)));
    d.mus_synth.getReceiver().send(msg, -1);
catch
    % The volume is not worth stopping the game for.
end
end
