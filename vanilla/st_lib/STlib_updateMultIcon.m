function mi = STlib_updateMultIcon(d, mi, refresh)
%STLIB_UPDATEMULTICON  Draw the current picture if it changed or on a refresh.
inum = mi.inum(d);
if mi.on(d) && (mi.oldinum ~= inum || refresh) && inum ~= -1
    if mi.oldinum ~= -1
        P = W_CachePatch(d, mi.p(mi.oldinum + 1));
        x = mi.x - P.leftoffset;
        y = mi.y - P.topoffset;
        w = P.width;
        h = P.height;

        if y - 168 < 0
            error('doom:updateMultIcon', 'updateMultIcon: y - ST_Y < 0');
        end

        V_CopyRect(d, x, y - 168, 4, w, h, x, y, 0);
    end
    V_DrawPatch(d, mi.x, mi.y, 0, mi.p(inum + 1));
    mi.oldinum = inum;
end
end
