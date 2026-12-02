function check = R_FindPlane(d, height, picnum, lightlevel)
%R_FINDPLANE  The visplane of this height, picture and light, made new if there is none yet.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if picnum == d.skyflatnum
    height = 0;                 % all skys map together
    lightlevel = 0;
end

last = d.lastvisplane;
ph = d.pl_height;
pp = d.pl_picnum;
pl = d.pl_lightlevel;
for check = 1:last
    if height == ph(check) && picnum == pp(check) && lightlevel == pl(check)
        return;
    end
end
check = last + 1;

if last == 128
    error('doom:R_FindPlane', 'R_FindPlane: no more visplanes');
end

d.lastvisplane = check;

d.pl_height(check) = height;
d.pl_picnum(check) = picnum;
d.pl_lightlevel(check) = lightlevel;
d.pl_minx(check) = 320;
d.pl_maxx(check) = -1;

d.pl_top(:, check) = 255;
end
