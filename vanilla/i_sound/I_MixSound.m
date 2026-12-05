function [L, R] = I_MixSound(d, n)
%I_MIXSOUND  Mixes n samples of the 8 channels, as C's I_UpdateSound does, and moves them on.
%   L and R are sums before C's clamp to 16 bits.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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

end
