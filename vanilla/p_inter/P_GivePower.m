function given = P_GivePower(d, p, power)
%P_GIVEPOWER  Give a power. power is the C number.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if power == E.pw_invulnerability
    d.pl_powers(p, power + 1) = E.INVULNTICS;
    given = true;
    return;
end

if power == E.pw_invisibility
    d.pl_powers(p, power + 1) = E.INVISTICS;
    d.mo_flags(d.pl_mo(p)) = bitor(d.mo_flags(d.pl_mo(p)), E.MF_SHADOW);
    given = true;
    return;
end

if power == E.pw_infrared
    d.pl_powers(p, power + 1) = E.INFRATICS;
    given = true;
    return;
end

if power == E.pw_ironfeet
    d.pl_powers(p, power + 1) = E.IRONTICS;
    given = true;
    return;
end

if power == E.pw_strength
    P_GiveBody(d, p, 100);
    d.pl_powers(p, power + 1) = 1;
    given = true;
    return;
end

if d.pl_powers(p, power + 1)
    given = false;    % already got it
    return;
end

d.pl_powers(p, power + 1) = 1;
given = true;
end
