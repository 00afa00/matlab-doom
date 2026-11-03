function ok = dm_los(map, x0, y0, x1, y1)
%DM_LOS  True if there is an unobstructed line of sight between two points.
dx = x1 - x0; dy = y1 - y0;
d = hypot(dx, dy);
if d < 1e-6, ok = true; return; end
wallD = dm_castray(map, x0, y0, dx/d, dy/d);
ok = wallD > d;
end
