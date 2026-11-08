function R_SetViewSize(d, blocks, detail)
%R_SETVIEWSIZE  Change nothing yet, because it might be in the middle of a refresh.
d.setsizeneeded = true;
d.setblocks = blocks;
d.setdetail = detail;
end
