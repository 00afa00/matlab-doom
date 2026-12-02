function A_BrainScream(d, mo)
%A_BRAINSCREAM  The boss brain dies in a row of explosions.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
x = wrap32(d.mo_x(mo) - 12845056);          % 196*FRACUNIT
while x < wrap32(d.mo_x(mo) + 20971520)     % 320*FRACUNIT
    y = wrap32(d.mo_y(mo) - 20971520);
    z = 128 + P_Random(d) * 131072;         % 2*FRACUNIT
    th = P_SpawnMobj(d, x, y, z, E.MT_ROCKET);
    d.mo_momz(th) = P_Random(d) * 512;

    P_SetMobjState(d, th, E.S_BRAINEXPLODE1);

    d.mo_tics(th) = d.mo_tics(th) - bitand(P_Random(d), 7);
    if d.mo_tics(th) < 1
        d.mo_tics(th) = 1;
    end
    x = wrap32(x + 524288);                 % FRACUNIT*8
end

S_StartSound(d, 0, E.sfx_bosdth);
end
