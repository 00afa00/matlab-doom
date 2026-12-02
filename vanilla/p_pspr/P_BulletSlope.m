function P_BulletSlope(d, mo)
%P_BULLETSLOPE  Sets a slope so a near miss is at aproximately the height of the intended target.
% see which target is to be aimed at

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

an = d.mo_angle(mo);
d.bulletslope = P_AimLineAttack(d, mo, an, 16 * 64 * 65536);

if ~d.linetarget
    an = mod(an + 67108864, 4294967296);    % 1 << 26
    d.bulletslope = P_AimLineAttack(d, mo, an, 16 * 64 * 65536);
    if ~d.linetarget
        an = mod(an - 134217728, 4294967296);    % 2 << 26
        d.bulletslope = P_AimLineAttack(d, mo, an, 16 * 64 * 65536);
    end
end
end
