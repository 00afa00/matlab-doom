function M_ClearRandom(d)
%M_CLEARRANDOM  Start both random sequences from the beginning.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.rndindex = 0;
d.prndindex = 0;
end
