function it = HUlib_initIText(d, x, y, font, startchar, on)
%HULIB_INITITEXT  An input text widget. lm is the left margin, default start of text.
it = struct('l', HUlib_initTextLine(d, x, y, font, startchar), 'lm', 0, 'on', on, 'laston', true);
end
