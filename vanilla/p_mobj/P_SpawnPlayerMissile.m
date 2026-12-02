function P_SpawnPlayerMissile(d, source, type)
%P_SPAWNPLAYERMISSILE  Launch a player's missile. Tries to aim at a nearby monster.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

% see which target is to be aimed at
an = d.mo_angle(source);
slope = P_AimLineAttack(d, source, an, 67108864);   % 16*64*FRACUNIT

if d.linetarget == 0
    an = mod(an + 67108864, 4294967296);            % 1<<26
    slope = P_AimLineAttack(d, source, an, 67108864);

    if d.linetarget == 0
        an = mod(an - 134217728, 4294967296);       % 2<<26
        slope = P_AimLineAttack(d, source, an, 67108864);
    end

    if d.linetarget == 0
        an = d.mo_angle(source);
        slope = 0;
    end
end

x = d.mo_x(source);
y = d.mo_y(source);
z = wrap32(d.mo_z(source) + 2097152);               % 4*8*FRACUNIT

th = P_SpawnMobj(d, x, y, z, type);

if d.mi_seesound(type + 1)
    S_StartSound(d, th, d.mi_seesound(type + 1));
end

d.mo_target(th) = source;
d.mo_angle(th) = an;
d.mo_momx(th) = FixedMul(d.mi_speed(type + 1), d.finecosine(floor(an / 524288) + 1));
d.mo_momy(th) = FixedMul(d.mi_speed(type + 1), d.finesine(floor(an / 524288) + 1));
d.mo_momz(th) = FixedMul(d.mi_speed(type + 1), slope);

P_CheckMissileSpawn(d, th);
end
