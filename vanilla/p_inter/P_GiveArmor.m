function given = P_GiveArmor(d, p, armortype)
%P_GIVEARMOR  Returns false if the armor is worse than the current armor.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

hits = armortype * 100;
if d.pl_armorpoints(p) >= hits
    given = false;    % don't pick up
    return;
end

d.pl_armortype(p) = armortype;
d.pl_armorpoints(p) = hits;

given = true;
end
