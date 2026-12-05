function handle = I_RegisterSong(d, lump)
%I_REGISTERSONG  Makes a song ready from its lump number. Returns 1, as the reference program.
%   A MUS lump is converted. A lump already in MIDI, as in Freedoom, is used directly.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

handle = 1;
d.mus_sequence = [];
if ~d.mus_on, return; end
if d.snd_capture
    data = W_CacheLumpNum(d, lump);
    if numel(data) >= 4 && isequal(char(data(1:3)'), 'MUS')
        data = mus2mid(data);
    end
    d.mus_midi = data;
    return;
end
try
    data = W_CacheLumpNum(d, lump);
    if numel(data) >= 4 && isequal(char(data(1:3)'), 'MUS')
        data = mus2mid(data);
    end
    stream = java.io.ByteArrayInputStream(typecast(data(:), 'int8'));
    d.mus_sequence = javax.sound.midi.MidiSystem.getSequence(stream);
catch err
    fprintf('No music for this song: %s\n', strtok(err.message, newline));
end
end
