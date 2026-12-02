function A_BFGSpray(d, mo)
%A_BFGSPRAY  Spawn a BFG explosion on every monster in view. This action takes a mobj.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
% offset angles from its attack angle
for i = 0:39
    an = mod(d.mo_angle(mo) - fix(E.ANG90 / 2) + fix(E.ANG90 / 40) * i, 4294967296);

    % mo->target is the originator (player)
    %  of the missile
    P_AimLineAttack(d, d.mo_target(mo), an, 16 * 64 * 65536);

    if ~d.linetarget
        continue;
    end

    P_SpawnMobj(d, d.mo_x(d.linetarget), d.mo_y(d.linetarget), ...
        wrap32(d.mo_z(d.linetarget) + floor(d.mo_height(d.linetarget) / 4)), E.MT_EXTRABFG);

    damage = 0;
    for j = 0:14
        damage = damage + bitand(P_Random(d), 7) + 1;
    end

    P_DamageMobj(d, d.linetarget, d.mo_target(mo), d.mo_target(mo), damage);
end
end
