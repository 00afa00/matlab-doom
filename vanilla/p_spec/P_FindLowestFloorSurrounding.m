function floor = P_FindLowestFloorSurrounding(d, sec)
%P_FINDLOWESTFLOORSURROUNDING  Lowest floor height in the surrounding sectors.
floor = d.sec_floorheight(sec);

for i = 0:d.sec_linecount(sec) - 1
    check = d.sec_linelist(d.sec_linestart(sec) + i);
    other = getNextSector(d, check, sec);

    if other == 0
        continue;
    end

    if d.sec_floorheight(other) < floor
        floor = d.sec_floorheight(other);
    end
end
end
