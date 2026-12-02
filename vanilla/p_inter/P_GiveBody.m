function given = P_GiveBody(d, p, num)
%P_GIVEBODY  Returns false if the body isn't needed at all.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.pl_health(p) >= d.E.MAXHEALTH
    given = false;
    return;
end

d.pl_health(p) = d.pl_health(p) + num;
if d.pl_health(p) > d.E.MAXHEALTH
    d.pl_health(p) = d.E.MAXHEALTH;
end
d.mo_health(d.pl_mo(p)) = d.pl_health(p);

given = true;
end
