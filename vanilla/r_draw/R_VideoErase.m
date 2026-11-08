function R_VideoErase(d, ofs, count)
%R_VIDEOERASE  Copy count bytes from screen 1 to screen 0, at the offset ofs in C's row order.
if count <= 0, return; end
lin = ofs : ofs + count - 1;
row = floor(lin / 320);
ind = (lin - row * 320) * 200 + row + 1;
d.scr0(ind) = d.scr1(ind);
end
