function r = P_Random(d)
%P_RANDOM  The next number of the game's random sequence. Demos depend on it.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.prndindex = mod(d.prndindex + 1, 256);
r = d.rndtable(d.prndindex + 1);
end
