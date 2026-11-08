function D_PageTicker(d)
%D_PAGETICKER  Handles timing for warped projection.
d.pagetic = d.pagetic - 1;
if d.pagetic < 0
    D_AdvanceDemo(d);
end
end
