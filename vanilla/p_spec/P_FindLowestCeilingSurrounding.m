function height = P_FindLowestCeilingSurrounding(d, sec)
%P_FINDLOWESTCEILINGSURROUNDING  Lowest ceiling in the surrounding sectors.
height = d.E.MAXINT;

for i = 0:d.sec_linecount(sec) - 1
    check = d.sec_linelist(d.sec_linestart(sec) + i);
    other = getNextSector(d, check, sec);

    if other == 0
        continue;
    end

    if d.sec_ceilingheight(other) < height
        height = d.sec_ceilingheight(other);
    end
end
end
