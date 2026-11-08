function I_SetPalette(d, bytes)
%I_SETPALETTE  The 768 palette bytes: keeps their hash for tests, and colours the window.
bytes = double(bytes(:));
sum = 0;
for k = 1:768
    sum = mod(sum * 31 + bytes(k), 4294967296);
end
d.paletteSum = sum;

if d.fakeclock, return; end
% C runs each byte through the gamma table before use.
if ~isempty(d.gammatable)
    bytes = double(d.gammatable(d.usegamma + 1, bytes + 1));
end
d.i_palette = reshape(bytes, 3, 256)' / 255;
if ~isempty(d.i_fig), set(d.i_fig, 'Colormap', d.i_palette); end
end
