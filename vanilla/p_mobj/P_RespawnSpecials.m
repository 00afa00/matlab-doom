function P_RespawnSpecials(d)
%P_RESPAWNSPECIALS  Bring back the oldest queued item, in altdeath.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% only respawn items in deathmatch
if d.deathmatch ~= 2
    return;
end

% nothing left to respawn?
if d.iquehead == d.iquetail
    return;
end

% wait at least 30 seconds
t = d.iquetail + 1;
if d.leveltime - d.itemrespawntime(t) < 30 * 35
    return;
end

x = d.itemrespawn_x(t) * 65536;
y = d.itemrespawn_y(t) * 65536;

% spawn a teleport fog at the new spot
ss = R_PointInSubsector(d, x, y);
mo = P_SpawnMobj(d, x, y, d.sec_floorheight(d.ss_sector(ss)), E.MT_IFOG);
S_StartSound(d, mo, E.sfx_itmbk);

% find which type to spawn
i = 0;
while i < E.NUMMOBJTYPES
    if d.itemrespawn_type(t) == d.mi_doomednum(i + 1)
        break;
    end
    i = i + 1;
end

% spawn it
if bitand(d.mi_flags(i + 1), E.MF_SPAWNCEILING)
    z = E.ONCEILINGZ;
else
    z = E.ONFLOORZ;
end

mo = P_SpawnMobj(d, x, y, z, i);
d.mo_spawn_x(mo) = d.itemrespawn_x(t);
d.mo_spawn_y(mo) = d.itemrespawn_y(t);
d.mo_spawn_angle(mo) = d.itemrespawn_angle(t);
d.mo_spawn_type(mo) = d.itemrespawn_type(t);
d.mo_spawn_options(mo) = d.itemrespawn_options(t);
d.mo_angle(mo) = mod(E.ANG45 * fix(d.itemrespawn_angle(t) / 45), 4294967296);

% pull it from the que
d.iquetail = bitand(d.iquetail + 1, 127);      % ITEMQUESIZE - 1
end
