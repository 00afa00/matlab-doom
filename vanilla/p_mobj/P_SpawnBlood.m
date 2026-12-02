function P_SpawnBlood(d, x, y, z, damage)
%P_SPAWNBLOOD  Blood where a shot hit, smaller when the damage is smaller.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
r1 = P_Random(d);
r2 = P_Random(d);
z = wrap32(z + (r1 - r2) * 1024);
th = P_SpawnMobj(d, x, y, z, E.MT_BLOOD);
d.mo_momz(th) = 131072;
d.mo_tics(th) = d.mo_tics(th) - bitand(P_Random(d), 3);

if d.mo_tics(th) < 1
    d.mo_tics(th) = 1;
end

if damage <= 12 && damage >= 9
    P_SetMobjState(d, th, E.S_BLOOD2);
elseif damage < 9
    P_SetMobjState(d, th, E.S_BLOOD3);
end
end
