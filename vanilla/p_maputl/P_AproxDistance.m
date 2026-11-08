function r = P_AproxDistance(dx, dy)
%P_APROXDISTANCE  Gives an estimation of distance (not exact).
% abs of the lowest int stays negative in C, which wrap32 keeps.
dx = wrap32(abs(dx));
dy = wrap32(abs(dy));
if dx < dy
    r = wrap32(dx + dy - floor(dx / 2));
    return;
end
r = wrap32(dx + dy - floor(dy / 2));
end
