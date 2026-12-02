function mid = mus2mid(mus)
%MUS2MID  Converts Doom's MUS music to the bytes of a standard MIDI file, type 0.
%   mid = mus2mid(mus), both uint8 columns. The MIDI file has 70 ticks a quarter note at 120
%   beats a minute, which is the 140 Hz of a MUS tick, so every MUS delay is written as it is.
%   MUS channel 15 is the percussion, which is MIDI channel 9 (the tenth). The others get
%   MIDI channels in order of first use, skipping 9.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

mus = uint8(mus(:));
assert(numel(mus) >= 16 && isequal(char(mus(1:4)'), ['MUS' char(26)]), 'mus2mid:format', 'Not a MUS lump.');
p = double(mus(7)) + 256 * double(mus(8)) + 1;     % scorestart, as an index

% MUS controllers 0 to 14 as MIDI controllers. 0 is a program change, not used from this table.
controller_map = [0 32 1 7 10 11 91 93 64 67 120 123 126 127 121];

out = zeros(numel(mus) * 4 + 64, 1);    % grown below if ever needed
n = 0;
channel_map = -ones(1, 16);
velocity = 127 * ones(1, 16);           % a note without a volume repeats the channel's last one
queued = 0;

% Tempo 500000 microseconds a quarter note, stated even though it is MIDI's default.
writeBytes([0 255 81 3 7 161 32]);

total = numel(mus);
while p <= total
    event = double(mus(p));
    p = p + 1;
    type = bitand(floor(event / 16), 7);
    channel = midiChannel(bitand(event, 15));

    switch type
        case 0      % release note
            key = readByte();
            writeEvent([128 + channel, bitand(key, 127), 0]);

        case 1      % play note, with a new volume if the top bit is set
            key = readByte();
            if key >= 128
                velocity(channel + 1) = bitand(readByte(), 127);
            end
            writeEvent([144 + channel, bitand(key, 127), velocity(channel + 1)]);

        case 2      % pitch wheel: 0 to 255, 128 is the middle
            wheel = readByte() * 64;
            writeEvent([224 + channel, bitand(wheel, 127), bitand(floor(wheel / 128), 127)]);

        case 3      % system event: a controller with no value
            number = readByte();
            assert(number >= 10 && number <= 14, 'mus2mid:format', 'Bad MUS system event %d.', number);
            writeEvent([176 + channel, controller_map(number + 1), 0]);

        case 4      % change controller
            number = readByte();
            value = readByte();
            if number == 0
                writeEvent([192 + channel, bitand(value, 127)]);    % the instrument
            else
                assert(number <= 9, 'mus2mid:format', 'Bad MUS controller %d.', number);
                writeEvent([176 + channel, controller_map(number + 1), min(value, 127)]);
            end

        case 5      % end of a measure, nothing to do

        case 6      % end of the score
            break;

        otherwise
            error('mus2mid:format', 'Bad MUS event type %d.', type);
    end

    % The top bit of the event says a delay follows, in 7 bit groups, highest first.
    if event >= 128
        delay = 0;
        while true
            b = readByte();
            delay = delay * 128 + bitand(b, 127);
            if b < 128, break; end
        end
        queued = queued + delay;
    end
end

% End of track, after the last delay, so a looping song keeps its full length.
writeTime();
writeBytes([255 47 0]);

trackLength = n;
header = [uint8('MThd') 0 0 0 6, 0 0, 0 1, 0 70, uint8('MTrk') ...
    bytes4(trackLength)];
mid = [uint8(header(:)); uint8(out(1:n))];

    function b = readByte()
        assert(p <= total, 'mus2mid:format', 'A MUS lump ends in the middle of an event.');
        b = double(mus(p));
        p = p + 1;
    end

    function c = midiChannel(musChannel)
        if musChannel == 15
            c = 9;
            return;
        end
        c = channel_map(musChannel + 1);
        if c < 0
            c = max(channel_map) + 1;
            if c == 9, c = 10; end
            channel_map(musChannel + 1) = c;
            % First use of a channel: all notes off. Some synthesizers need this to start clean.
            writeEvent([176 + c, 123, 0]);
        end
    end

    function writeEvent(bytes)
        writeTime();
        writeBytes(bytes);
    end

    function writeTime()
        % A MIDI variable length number, highest group first.
        t = queued;
        queued = 0;
        groups = mod(t, 128);
        t = floor(t / 128);
        while t > 0
            groups = [mod(t, 128) + 128, groups]; %#ok<AGROW>
            t = floor(t / 128);
        end
        writeBytes(groups);
    end

    function writeBytes(bytes)
        k = numel(bytes);
        if n + k > numel(out), out(2 * numel(out)) = 0; end
        out(n + 1:n + k) = bytes;
        n = n + k;
    end
end

function b = bytes4(v)
b = [floor(v / 16777216), mod(floor(v / 65536), 256), mod(floor(v / 256), 256), mod(v, 256)];
end
