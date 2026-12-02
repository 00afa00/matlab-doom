function P_RemoveActivePlat(d, plat)
%P_REMOVEACTIVEPLAT  Remove a plat's thinker and free its slot in activeplats.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:d.E.MAXPLATS
    if plat == d.activeplats(i)
        d.sec_specialdata(d.th_data{d.activeplats(i)}.sector) = 0;
        P_RemoveThinker(d, d.activeplats(i));
        d.activeplats(i) = 0;

        return;
    end
end
error('doom:P_RemoveActivePlat', 'P_RemoveActivePlat: can''t find plat!');
end
