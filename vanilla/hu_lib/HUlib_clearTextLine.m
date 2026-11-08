function t = HUlib_clearTextLine(d, t) %#ok<INUSL>
%HULIB_CLEARTEXTLINE  Empty a line of text. t.l holds its character codes, t.len their number.
t.len = 0;
t.l = [];
t.needsupdate = 1;
end
