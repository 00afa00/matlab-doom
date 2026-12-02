function I_UpdateSound(d)
%I_UPDATESOUND  Mixes the channels, as C does, and writes as much as the line should be holding.
%   The frame rate varies, so unlike C this does not mix a fixed 512 samples: it tops the line up
%   to a level that outlasts a slow frame, 125 ms. Often called, and does nothing if it is full.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.snd_on, return; end
line = d.snd_line;
try
    free = line.available();
catch
    % A lost device is not worth stopping the game for.
    I_ShutdownSound(d);
    return;
end
n = floor((5512 - (d.snd_bufbytes - free)) / 4);
if n < 64, return; end

L = zeros(n, 1);
R = zeros(n, 1);
for chan = find(d.mix_active)'
    id = d.mix_id(chan);
    if d.sfx_link(id + 1), id = d.sfx_link(id + 1); end
    data = d.snd_data{id + 1};
    pos = d.mix_pos(chan);
    rem0 = d.mix_rem(chan);
    step = d.mix_step(chan);
    if step <= 0, d.mix_active(chan) = false; continue; end

    % After k steps C's pointer is at pos + floor((rem0 + k * step) / 65536). The channel
    % ends at the first k that takes it to the end of the data.
    m = min(n, ceil(((numel(data) - pos) * 65536 - rem0) / step));
    s = data(pos + floor((rem0 + (0:m - 1)' * step) / 65536) + 1);
    % C's vol_lookup is (i * (j - 128) * 256) / 127, truncated.
    L(1:m) = L(1:m) + fix(d.mix_lv(chan) * 256 * s / 127);
    R(1:m) = R(1:m) + fix(d.mix_rv(chan) * 256 * s / 127);

    total = rem0 + m * step;
    pos = pos + floor(total / 65536);
    d.mix_pos(chan) = pos;
    d.mix_rem(chan) = mod(total, 65536);
    if pos >= numel(data), d.mix_active(chan) = false; end
end

try
    % int16 saturates to C's clamp. Left and right alternate, little-endian.
    out = int16([L R]');
    bytes = typecast(out(:), 'int8');
    line.write(bytes, int32(0), int32(numel(bytes)));
catch
    % A lost device is not worth stopping the game for.
    I_ShutdownSound(d);
end
end
