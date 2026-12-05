function I_SetPalette(d, bytes)
%I_SETPALETTE  The 768 palette bytes: keeps their hash for tests, and colours the window.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

bytes = double(bytes(:));
sum = 0;
for k = 1:768
    sum = mod(sum * 31 + bytes(k), 4294967296);
end
d.paletteSum = sum;

if d.fakeclock && isempty(d.i_capture), return; end   % demovideo needs the colours
% C runs each byte through the gamma table before use.
if ~isempty(d.gammatable)
    bytes = double(d.gammatable(d.usegamma + 1, bytes + 1));
end
d.i_palette = reshape(bytes, 3, 256)' / 255;
if ~isempty(d.i_fig), set(d.i_fig, 'Colormap', d.i_palette); end
end
