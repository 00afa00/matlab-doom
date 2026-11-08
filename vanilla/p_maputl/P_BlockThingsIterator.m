function r = P_BlockThingsIterator(d, x, y, func)
%P_BLOCKTHINGSITERATOR  Calls func(d, thing) for the things of a map block, until it returns false.
if x < 0 || y < 0 || x >= d.bmapwidth || y >= d.bmapheight
    r = true;
    return;
end
mobj = d.blocklinks(y * d.bmapwidth + x + 1);
while mobj > 0
    if ~func(d, mobj)
        r = false;
        return;
    end
    % read after the call, as in C, even if func removed the thing
    mobj = d.mo_bnext(mobj);
end
r = true;
end
