function P_ActivateInStasis(d, tag)
%P_ACTIVATEINSTASIS  Restart the plats of a tag that are in stasis.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:d.E.MAXPLATS
    pl = d.activeplats(i);
    if pl ~= 0 && d.th_data{pl}.tag == tag && d.th_data{pl}.status == d.E.in_stasis
        d.th_data{pl}.status = d.th_data{pl}.oldstatus;
        d.th_func(pl) = d.E.TH_PLAT;
    end
end
end
