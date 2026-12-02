function A_Saw(d, p, psp) %#ok<INUSD>
%A_SAW  Chainsaw attack.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
mo = d.pl_mo(p);

damage = 2 * (rem(P_Random(d), 10) + 1);
angle = d.mo_angle(mo);
r1 = P_Random(d);
r2 = P_Random(d);
angle = mod(angle + (r1 - r2) * 262144, 4294967296);

% use meleerange + 1 se the puff doesn't skip the flash
slope = P_AimLineAttack(d, mo, angle, E.MELEERANGE + 1);
P_LineAttack(d, mo, angle, E.MELEERANGE + 1, slope, damage);

if ~d.linetarget
    S_StartSound(d, mo, E.sfx_sawful);
    return;
end
S_StartSound(d, mo, E.sfx_sawhit);

% turn to face target
angle = R_PointToAngle2(d, d.mo_x(mo), d.mo_y(mo), ...
    d.mo_x(d.linetarget), d.mo_y(d.linetarget));
% ANG90 is a C int, so -ANG90/20 truncates as an int, then compares as unsigned.
ang90d20 = fix(E.ANG90 / 20);
ang90d21 = fix(E.ANG90 / 21);
delta = mod(angle - d.mo_angle(mo), 4294967296);
if delta > E.ANG180
    if delta < 4294967296 - ang90d20
        d.mo_angle(mo) = mod(angle + ang90d21, 4294967296);
    else
        d.mo_angle(mo) = mod(d.mo_angle(mo) - ang90d20, 4294967296);
    end
else
    if delta > ang90d20
        d.mo_angle(mo) = mod(angle - ang90d21, 4294967296);
    else
        d.mo_angle(mo) = mod(d.mo_angle(mo) + ang90d20, 4294967296);
    end
end
d.mo_flags(mo) = bitor(d.mo_flags(mo), E.MF_JUSTATTACKED);
end
