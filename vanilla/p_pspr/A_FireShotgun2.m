function A_FireShotgun2(d, p, psp) %#ok<INUSD>
%A_FIRESHOTGUN2  Super shotgun attack.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

mo = d.pl_mo(p);
S_StartSound(d, mo, d.E.sfx_dshtgn);
P_SetMobjState(d, mo, d.E.S_PLAY_ATK2);

ammo = d.wi_ammo(d.pl_readyweapon(p) + 1);
d.pl_ammo(p, ammo + 1) = d.pl_ammo(p, ammo + 1) - 2;

P_SetPsprite(d, p, 2, d.wi_flashstate(d.pl_readyweapon(p) + 1));

P_BulletSlope(d, mo);

for i = 0:19
    damage = 5 * (rem(P_Random(d), 3) + 1);
    angle = d.mo_angle(mo);
    r1 = P_Random(d);
    r2 = P_Random(d);
    angle = mod(angle + (r1 - r2) * 524288, 4294967296);
    r1 = P_Random(d);
    r2 = P_Random(d);
    P_LineAttack(d, mo, angle, d.E.MISSILERANGE, wrap32(d.bulletslope + (r1 - r2) * 32), damage);
end
end
