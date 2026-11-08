function r = SlopeDiv(num, den)
%SLOPEDIV  The index into tantoangle. Arguments are unsigned in C.
if den < 512
    r = 2048;
    return;
end
q = floor(mod(num * 8, 4294967296) / floor(den / 256));
if q <= 2048
    r = q;
else
    r = 2048;
end
end
