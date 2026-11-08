function EV_TurnTagLightsOff(d, line)
%EV_TURNTAGLIGHTSOFF  Turn the lights of a line's tag off.
for sector = 1:d.numsectors
    if d.sec_tag(sector) == d.ln_tag(line)
        min = d.sec_lightlevel(sector);
        for i = 0:d.sec_linecount(sector) - 1
            templine = d.sec_linelist(d.sec_linestart(sector) + i);
            tsec = getNextSector(d, templine, sector);
            if tsec == 0
                continue;
            end
            if d.sec_lightlevel(tsec) < min
                min = d.sec_lightlevel(tsec);
            end
        end
        d.sec_lightlevel(sector) = min;
    end
end
end
