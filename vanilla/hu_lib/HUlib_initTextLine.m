function t = HUlib_initTextLine(d, x, y, f, sc)
%HULIB_INITTEXTLINE  A line of text at x, y. f is the font's lump numbers, sc its first character.
t = struct('x', x, 'y', y, 'f', f, 'sc', sc, 'l', [], 'len', 0, 'needsupdate', 0);
t = HUlib_clearTextLine(d, t);
end
