function per = STlib_updatePercent(d, per, refresh)
%STLIB_UPDATEPERCENT  Draw a percent widget. The sign is drawn only on a refresh.
if refresh && per.n.on(d)
    V_DrawPatch(d, per.n.x, per.n.y, 0, per.p);
end
per.n = STlib_updateNum(d, per.n, refresh);
end
