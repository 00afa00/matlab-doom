function it = HUlib_resetIText(d, it)
%HULIB_RESETITEXT  Clear the line. Resets the left margin as well.
it.lm = 0;
it.l = HUlib_clearTextLine(d, it.l);
end
