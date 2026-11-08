function P_RemoveActiveCeiling(d, c)
%P_REMOVEACTIVECEILING  Remove a ceiling's thinker.
for i = 1:d.E.MAXCEILINGS
    if d.activeceilings(i) == c
        d.sec_specialdata(d.th_data{d.activeceilings(i)}.sector) = 0;
        P_RemoveThinker(d, d.activeceilings(i));
        d.activeceilings(i) = 0;
        break;
    end
end
end
