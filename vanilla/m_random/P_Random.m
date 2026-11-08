function r = P_Random(d)
%P_RANDOM  The next number of the game's random sequence. Demos depend on it.
d.prndindex = mod(d.prndindex + 1, 256);
r = d.rndtable(d.prndindex + 1);
end
