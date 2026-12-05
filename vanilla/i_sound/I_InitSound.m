function I_InitSound(d)
%I_INITSOUND  Opens the sound output and music. With no device, or a fake clock, all stays silent.
%   Sound effects are mixed as Doom's mixer does, at 11025 Hz in 16 bit stereo, and written to
%   one Java line, which plays them in its own thread. Reading a sample is left until first use.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.snd_on = false;
d.mus_on = false;
I_SetChannels(d);
if d.snd_capture
    % demovideo: the game's own mixer with no device, and the music calls kept for later.
    d.snd_data = cell(d.E.NUMSFX, 1);
    d.snd_rate = zeros(d.E.NUMSFX, 1);
    d.snd_on = true;
    d.mus_on = true;
    d.mus_log(end + 1, :) = {d.frameCounter, 'volume', d.snd_MusicVolume};
    return;
end
if d.fakeclock || ~usejava('jvm'), return; end
if isempty(d.snd_data)
    d.snd_data = cell(d.E.NUMSFX, 1);
    d.snd_rate = zeros(d.E.NUMSFX, 1);
end
try
    fmt = javax.sound.sampled.AudioFormat(single(11025), int32(16), int32(2), true, false);
    line = javax.sound.sampled.AudioSystem.getSourceDataLine(fmt);
    line.open(fmt, int32(11024));   % half a second, in 4 byte frames
    line.start();
    % Only the first write takes long, about 100 ms. Make it here, not during play.
    line.write(zeros(1, 4, 'int8'), int32(0), int32(4));
    d.snd_line = line;
    d.snd_bufbytes = line.getBufferSize();
    d.snd_on = true;
catch err
    fprintf('No sound: %s\n', strtok(err.message, newline));
end
I_InitMusic(d);
end
