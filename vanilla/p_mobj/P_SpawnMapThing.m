function P_SpawnMapThing(d, x, y, angle, type, options)
%P_SPAWNMAPTHING  Spawn a thing from the map. The arguments are in map units.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% count deathmatch start positions
if type == 11
    if d.deathmatch_p < 10
        d.deathmatch_p = d.deathmatch_p + 1;
        d.deathmatchstarts(d.deathmatch_p, :) = [x y angle type options];
    end
    return;
end

% check for players specially
if type <= 4
    % save spots for respawning in network games
    d.playerstarts(type, :) = [x y angle type options];
    if ~d.deathmatch
        P_SpawnPlayer(d, [x y angle type options]);
    end

    return;
end

% options is a short in C and may be negative, which bitand does not accept.
bits = mod(options, 65536);

% check for apropriate skill level
if ~d.netgame && bitand(bits, 16)
    return;
end

if d.gameskill == E.sk_baby
    bit = 1;
elseif d.gameskill == E.sk_nightmare
    bit = 4;
else
    bit = 2 ^ (d.gameskill - 1);
end

if ~bitand(bits, bit)
    return;
end

% find which type to spawn
i = 0;
while i < E.NUMMOBJTYPES
    if type == d.mi_doomednum(i + 1)
        break;
    end
    i = i + 1;
end

if i == E.NUMMOBJTYPES
    error('doom:P_SpawnMapThing', 'P_SpawnMapThing: Unknown type %i at (%i, %i)', type, x, y);
end

% don't spawn keycards and players in deathmatch
if d.deathmatch && bitand(d.mi_flags(i + 1), E.MF_NOTDMATCH)
    return;
end

% don't spawn any monsters if -nomonsters
if d.nomonsters && (i == E.MT_SKULL || bitand(d.mi_flags(i + 1), E.MF_COUNTKILL))
    return;
end

% spawn it
fx = x * 65536;
fy = y * 65536;

if bitand(d.mi_flags(i + 1), E.MF_SPAWNCEILING)
    z = E.ONCEILINGZ;
else
    z = E.ONFLOORZ;
end

mobj = P_SpawnMobj(d, fx, fy, z, i);
d.mo_spawn_x(mobj) = x;
d.mo_spawn_y(mobj) = y;
d.mo_spawn_angle(mobj) = angle;
d.mo_spawn_type(mobj) = type;
d.mo_spawn_options(mobj) = options;

if d.mo_tics(mobj) > 0
    d.mo_tics(mobj) = 1 + mod(P_Random(d), d.mo_tics(mobj));
end
if bitand(d.mo_flags(mobj), E.MF_COUNTKILL)
    d.totalkills = d.totalkills + 1;
end
if bitand(d.mo_flags(mobj), E.MF_COUNTITEM)
    d.totalitems = d.totalitems + 1;
end

d.mo_angle(mobj) = mod(E.ANG45 * fix(angle / 45), 4294967296);
if bitand(bits, E.MTF_AMBUSH)
    d.mo_flags(mobj) = bitor(d.mo_flags(mobj), E.MF_AMBUSH);
end
end
