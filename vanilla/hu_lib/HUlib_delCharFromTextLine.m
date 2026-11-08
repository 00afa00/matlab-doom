function [t, deleted] = HUlib_delCharFromTextLine(d, t) %#ok<INUSL>
%HULIB_DELCHARFROMTEXTLINE  Remove the last character, if there is one.
if t.len == 0
    deleted = false;
else
    t.l = t.l(1:t.len - 1);
    t.len = t.len - 1;
    t.needsupdate = 4;
    deleted = true;
end
end
