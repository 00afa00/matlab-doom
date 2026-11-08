function height = P_FindHighestCeilingSurrounding(d, sec)
%P_FINDHIGHESTCEILINGSURROUNDING  Highest ceiling in the surrounding sectors.
height = 0;

for i = 0:d.sec_linecount(sec) - 1
    check = d.sec_linelist(d.sec_linestart(sec) + i);
    other = getNextSector(d, check, sec);

    if other == 0
        continue;
    end

    if d.sec_ceilingheight(other) > height
        height = d.sec_ceilingheight(other);
    end
end
end
