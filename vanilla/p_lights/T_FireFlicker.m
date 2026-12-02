function T_FireFlicker(d, id)
%T_FIREFLICKER  One tic of a firelight flicker.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

flick = d.th_data{id};

flick.count = flick.count - 1;
if flick.count ~= 0
    d.th_data{id} = flick;
    return;
end

amount = bitand(P_Random(d), 3) * 16;

if d.sec_lightlevel(flick.sector) - amount < flick.minlight
    d.sec_lightlevel(flick.sector) = flick.minlight;
else
    d.sec_lightlevel(flick.sector) = flick.maxlight - amount;
end

flick.count = 4;
d.th_data{id} = flick;
end
