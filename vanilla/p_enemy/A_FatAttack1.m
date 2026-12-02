function A_FatAttack1(d, actor)
%A_FATATTACK1  A mancubus fires two missiles.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

FATSPREAD = 134217728;      % ANG90/8

A_FaceTarget(d, actor);
% Change direction to ...
d.mo_angle(actor) = mod(d.mo_angle(actor) + FATSPREAD, 4294967296);
P_SpawnMissile(d, actor, d.mo_target(actor), d.E.MT_FATSHOT);

mo = P_SpawnMissile(d, actor, d.mo_target(actor), d.E.MT_FATSHOT);
d.mo_angle(mo) = mod(d.mo_angle(mo) + FATSPREAD, 4294967296);
an = floor(d.mo_angle(mo) / 524288);
d.mo_momx(mo) = FixedMul(d.mi_speed(d.mo_type(mo) + 1), d.finecosine(an + 1));
d.mo_momy(mo) = FixedMul(d.mi_speed(d.mo_type(mo) + 1), d.finesine(an + 1));
end
