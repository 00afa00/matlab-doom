function [t, added] = HUlib_addCharToTextLine(d, t, ch) %#ok<INUSL>
%HULIB_ADDCHARTOTEXTLINE  Add a character, if the line has room for it. HU_MAXLINELENGTH is 80.
if t.len == 80
    added = false;
else
    t.len = t.len + 1;
    t.l(t.len) = double(ch);
    t.needsupdate = 4;
    added = true;
end
end
