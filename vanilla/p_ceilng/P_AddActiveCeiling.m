function P_AddActiveCeiling(d, c)
%P_ADDACTIVECEILING  Add an active ceiling. As in C, it is silently dropped if the array is full.
for i = 1:d.E.MAXCEILINGS
    if d.activeceilings(i) == 0
        d.activeceilings(i) = c;
        return;
    end
end
end
