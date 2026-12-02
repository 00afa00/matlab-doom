function P_AddActivePlat(d, plat)
%P_ADDACTIVEPLAT  Add a plat to the first free slot of activeplats.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:d.E.MAXPLATS
    if d.activeplats(i) == 0
        d.activeplats(i) = plat;
        return;
    end
end
error('doom:P_AddActivePlat', 'P_AddActivePlat: no more plats!');
end
