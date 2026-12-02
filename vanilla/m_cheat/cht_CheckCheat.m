function [cht, rc] = cht_CheckCheat(d, cht, key)
%CHT_CHECKCHEAT  Feed one key to a cheat sequence. rc is 1 if the sequence just completed.
%   Called in the st_stuff module, which handles the input. Use it as
%   [d.cheat_god, rc] = cht_CheckCheat(d, d.cheat_god, key), since C changes *cht.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

rc = 0;
if isempty(d.cheat_xlate_table)
    t = zeros(1, 256);
    for a = 0:255
        % SCRAMBLE(a)
        t(a + 1) = bitand(a, 1) * 128 + bitand(a, 2) * 32 + bitand(a, 4) + bitand(a, 8) * 2 ...
            + floor(bitand(a, 16) / 2) + bitand(a, 32) + floor(bitand(a, 64) / 32) ...
            + floor(bitand(a, 128) / 128);
    end
    d.cheat_xlate_table = t;
end

key = mod(key, 256);                        % C's char

if cht.p == 0
    cht.p = 1;                              % initialize if first time
end

if cht.sequence(cht.p) == 0
    cht.sequence(cht.p) = key;
    cht.p = cht.p + 1;
elseif d.cheat_xlate_table(key + 1) == cht.sequence(cht.p)
    cht.p = cht.p + 1;
else
    cht.p = 1;
end

if cht.sequence(cht.p) == 1
    cht.p = cht.p + 1;
elseif cht.sequence(cht.p) == 255           % end of sequence character
    cht.p = 1;
    rc = 1;
end
end
