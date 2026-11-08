function a = R_PointToAngle2(d, x1, y1, x2, y2)
%R_POINTTOANGLE2  Angle between two points. Like Doom, this also moves the view point.
d.viewx = x1;
d.viewy = y1;
a = R_PointToAngle(d, x2, y2);
end
