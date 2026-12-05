function I_SetMusicVolume(d, volume)
%I_SETMUSICVOLUME  The menu's 0 to 15, sent to the synthesizer as MIDI's Master Volume.
%   A song sets its channels' own volumes all the time, so those cannot be used for this.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.snd_capture
    d.mus_log(end + 1, :) = {d.frameCounter, 'volume', volume};
    return;
end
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
