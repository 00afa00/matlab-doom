function n = STlib_updateNum(d, n, refresh)
%STLIB_UPDATENUM  Draw a number widget if it is on.
if n.on(d)
    n = STlib_drawNum(d, n, refresh);
end
end
