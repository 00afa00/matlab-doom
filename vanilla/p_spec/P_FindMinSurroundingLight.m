function min = P_FindMinSurroundingLight(d, sector, max)
%P_FINDMINSURROUNDINGLIGHT  Minimum light from an adjacent sector.
min = max;
for i = 0:d.sec_linecount(sector) - 1
    line = d.sec_linelist(d.sec_linestart(sector) + i);
    check = getNextSector(d, line, sector);

    if check == 0
        continue;
    end

    if d.sec_lightlevel(check) < min
        min = d.sec_lightlevel(check);
    end
end
end
