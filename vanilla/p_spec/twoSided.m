function f = twoSided(d, sector, line)
%TWOSIDED  Whether a line of a sector is two-sided, given a sector id and a 0-based line index.
f = bitand(d.ln_flags(d.sec_linelist(d.sec_linestart(sector) + line)), d.E.ML_TWOSIDED);
end
