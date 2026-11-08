function s = getNextSector(d, line, sec)
%GETNEXTSECTOR  The sector next to the current one across a line, 0 if the line is not two-sided.
if ~bitand(d.ln_flags(line), d.E.ML_TWOSIDED)
    s = 0;
    return;
end

if d.ln_frontsector(line) == sec
    s = d.ln_backsector(line);
    return;
end

s = d.ln_frontsector(line);
end
