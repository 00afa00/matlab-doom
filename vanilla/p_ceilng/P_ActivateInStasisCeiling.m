function P_ActivateInStasisCeiling(d, line)
%P_ACTIVATEINSTASISCEILING  Restart a ceiling that's in stasis.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:d.E.MAXCEILINGS
    c = d.activeceilings(i);
    if c ~= 0 && d.th_data{c}.tag == d.ln_tag(line) && d.th_data{c}.direction == 0
        d.th_data{c}.direction = d.th_data{c}.olddirection;
        d.th_func(c) = d.E.TH_CEILING;
    end
end
end
