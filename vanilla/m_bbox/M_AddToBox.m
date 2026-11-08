function box = M_AddToBox(box, x, y)
%M_ADDTOBOX  Grow a box to hold a point. The "else" is Doom's: the first point sets only
%   left and bottom, so a box of one point is left with top and right still empty.
if x < box(3)
    box(3) = x;
elseif x > box(4)
    box(4) = x;
end
if y < box(2)
    box(2) = y;
elseif y > box(1)
    box(1) = y;
end
end
