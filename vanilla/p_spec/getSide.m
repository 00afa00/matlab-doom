function sd = getSide(d, currentSector, line, side)
%GETSIDE  A side id, given a sector id, a 0-based line index in the sector and the side (0/1).
sd = d.ln_sidenum(d.sec_linelist(d.sec_linestart(currentSector) + line), side + 1);
end
