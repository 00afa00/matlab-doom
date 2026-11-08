function EV_StartLightStrobing(d, line)
%EV_STARTLIGHTSTROBING  Start strobing lights (usually from a trigger).
secnum = -1;
while true
    secnum = P_FindSectorFromLineTag(d, line, secnum);
    if secnum < 0
        break;
    end
    sec = secnum + 1;
    if d.sec_specialdata(sec) ~= 0
        continue;
    end

    P_SpawnStrobeFlash(d, sec, d.E.SLOWDARK, 0);
end
end
