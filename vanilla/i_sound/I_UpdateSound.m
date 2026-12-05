function I_UpdateSound(d)
%I_UPDATESOUND  Mixes the channels, as C does, and writes as much as the line should be holding.
%   The frame rate varies, so unlike C this does not mix a fixed 512 samples: it tops the line up
%   to a level that outlasts a slow frame, 125 ms. Often called, and does nothing if it is full.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.snd_on || isempty(d.snd_line), return; end     % demovideo mixes by itself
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

[L, R] = I_MixSound(d, n);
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
