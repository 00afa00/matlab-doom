function M_Ticker(d)
%M_TICKER  The skull's animation.
d.skullAnimCounter = d.skullAnimCounter - 1;
if d.skullAnimCounter <= 0
    d.whichSkull = bitxor(d.whichSkull, 1);
    d.skullAnimCounter = 8;
end
end
