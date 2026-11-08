function frac = P_InterceptVector(v2, v1)
%P_INTERCEPTVECTOR  The fractional intercept point along the first divline.
%   Only called by the addthings and addlines traversers.
den = wrap32(FixedMul(floor(v1.dy / 256), v2.dx) - FixedMul(floor(v1.dx / 256), v2.dy));
if den == 0
    frac = 0;
    return;
end
num = wrap32(FixedMul(floor(wrap32(v1.x - v2.x) / 256), v1.dy) ...
    + FixedMul(floor(wrap32(v2.y - v1.y) / 256), v1.dx));
frac = FixedDiv(num, den);
end
