function handle = I_RegisterSong(d, lump)
%I_REGISTERSONG  Makes a song ready from its lump number. Returns 1, as the reference program.
%   A MUS lump is converted. A lump already in MIDI, as in Freedoom, is used directly.
handle = 1;
d.mus_sequence = [];
if ~d.mus_on, return; end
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
