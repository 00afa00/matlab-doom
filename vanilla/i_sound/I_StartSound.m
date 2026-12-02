function handle = I_StartSound(d, id, vol, sep, pitch, ~)
%I_STARTSOUND  C's addsfx: adds a sound to the mixer's 8 channels. Returns a handle.
%   vol is 0 to 15, sep 0 to 254, pitch 0 to 255. Priority is not used, as in C.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

handle = 0;
if ~d.snd_on, return; end

% A link plays the data of the sound it links to.
if d.sfx_link(id + 1), data = d.sfx_link(id + 1); else, data = id; end
if isempty(d.snd_data{data + 1}), loadSound(d, data); end

E = d.E;
% Chainsaw troubles. Play these sound effects only one at a time.
if id == E.sfx_sawup || id == E.sfx_sawidl || id == E.sfx_sawful || id == E.sfx_sawhit ...
        || id == E.sfx_stnmov || id == E.sfx_pistol
    i = find(d.mix_active & d.mix_id == id, 1);
    if ~isempty(i), d.mix_active(i) = false; end
end

% Find the first free channel, or else the one with the oldest sound.
slot = find(~d.mix_active, 1);
if isempty(slot)
    oldest = d.gametic;
    slot = 1;
    for i = 1:8
        if d.mix_start(i) < oldest
            slot = i;
            oldest = d.mix_start(i);
        end
    end
end

% Reset current handle number, limited to 100 to 65535.
if ~d.mix_handlenums, d.mix_handlenums = 100; end
handle = d.mix_handlenums;
d.mix_handlenums = mod(handle + 1, 65536);

d.mix_active(slot) = true;
d.mix_pos(slot) = 0;
d.mix_rem(slot) = 0;
d.mix_start(slot) = d.gametic;
d.mix_handle(slot) = handle;
d.mix_step(slot) = fix(d.snd_steptable(pitch + 1) * d.snd_rate(data + 1) / 11025);
[d.mix_lv(slot), d.mix_rv(slot)] = I_SoundVolumes(vol, sep);
d.mix_id(slot) = id;     % C catches duplicates by the id it was asked for
end

function loadSound(d, data)
% C's getsfx: the samples of a lump, padded with silence to a multiple of the mix size.
bytes = W_CacheLumpNum(d, I_GetSfxLumpNum(d, data));
size = numel(bytes);
paddedsize = fix((size - 8 + 511) / 512) * 512;
samples = zeros(paddedsize, 1);
samples(1:size - 8) = double(bytes(9:end)) - 128;
d.snd_data{data + 1} = samples;
% C plays all at 11025 Hz. A lump can say otherwise, as replacement sounds do.
rate = double(bytes(3)) + 256 * double(bytes(4));
if rate == 0, rate = 11025; end
d.snd_rate(data + 1) = rate;
end
