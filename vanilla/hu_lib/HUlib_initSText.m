function s = HUlib_initSText(d, x, y, h, font, startchar, on)
%HULIB_INITSTEXT  A scrolling text widget of h lines. on is a function handle of d.
first = HUlib_initTextLine(d, x, y, font, startchar);
s = struct('l', first, 'h', h, 'cl', 0, 'on', on, 'laston', true);
for i = 1:h - 1
    s.l(i + 1) = HUlib_initTextLine(d, x, y - i * (d.hu_fontheight + 1), font, startchar);
end
end
