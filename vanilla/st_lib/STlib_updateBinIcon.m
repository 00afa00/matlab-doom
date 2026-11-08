function bi = STlib_updateBinIcon(d, bi, refresh)
%STLIB_UPDATEBINICON  Draw the picture, or erase it, if the value changed or on a refresh.
val = bi.val(d);
if bi.on(d) && (bi.oldval ~= val || refresh)
    P = W_CachePatch(d, bi.p);
    x = bi.x - P.leftoffset;
    y = bi.y - P.topoffset;
    w = P.width;
    h = P.height;

    if y - 168 < 0
        error('doom:updateBinIcon', 'updateBinIcon: y - ST_Y < 0');
    end

    if val
        V_DrawPatch(d, bi.x, bi.y, 0, bi.p);
    else
        V_CopyRect(d, x, y - 168, 4, w, h, x, y, 0);
    end

    bi.oldval = val;
end
end
