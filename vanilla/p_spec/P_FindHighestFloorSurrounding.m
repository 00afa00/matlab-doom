function floor = P_FindHighestFloorSurrounding(d, sec)
%P_FINDHIGHESTFLOORSURROUNDING  Highest floor height in the surrounding sectors.
floor = -500 * 65536;

for i = 0:d.sec_linecount(sec) - 1
    check = d.sec_linelist(d.sec_linestart(sec) + i);
    other = getNextSector(d, check, sec);

    if other == 0
        continue;
    end

    if d.sec_floorheight(other) > floor
        floor = d.sec_floorheight(other);
    end
end
end
