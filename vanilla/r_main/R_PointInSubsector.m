function ss = R_PointInSubsector(d, x, y)
%R_POINTINSUBSECTOR  The subsector containing a point, found through the BSP tree.
if d.numnodes == 0
    ss = 1;
    return;
end
n = d.numnodes - 1;
while n < 32768
    node = n + 1;
    n = d.nd_children(node, R_PointOnSide(d, x, y, node) + 1);
end
ss = n - 32768 + 1;
end
