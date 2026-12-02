function T_LightFlash(d, id)
%T_LIGHTFLASH  Do flashing lights.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

flash = d.th_data{id};

flash.count = flash.count - 1;
if flash.count ~= 0
    d.th_data{id} = flash;
    return;
end

if d.sec_lightlevel(flash.sector) == flash.maxlight
    d.sec_lightlevel(flash.sector) = flash.minlight;
    flash.count = bitand(P_Random(d), flash.mintime) + 1;
else
    d.sec_lightlevel(flash.sector) = flash.maxlight;
    flash.count = bitand(P_Random(d), flash.maxtime) + 1;
end
d.th_data{id} = flash;
end
