function EV_StopPlat(d, line)
%EV_STOPPLAT  Put the moving plats of a line's tag in stasis.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for j = 1:d.E.MAXPLATS
    pl = d.activeplats(j);
    if pl ~= 0 && d.th_data{pl}.status ~= d.E.in_stasis && d.th_data{pl}.tag == d.ln_tag(line)
        d.th_data{pl}.oldstatus = d.th_data{pl}.status;
        d.th_data{pl}.status = d.E.in_stasis;
        d.th_func(pl) = 0;
    end
end
end
