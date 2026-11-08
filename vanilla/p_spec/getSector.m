function s = getSector(d, currentSector, line, side)
%GETSECTOR  A sector id, given a sector id, a 0-based line index in the sector and the side (0/1).
s = d.sd_sector(d.ln_sidenum(d.sec_linelist(d.sec_linestart(currentSector) + line), side + 1));
end
