function r = M_Random(d)
%M_RANDOM  The separate random sequence for things that do not affect the game.
d.rndindex = mod(d.rndindex + 1, 256);
r = d.rndtable(d.rndindex + 1);
end
