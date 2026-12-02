function A_SpawnFly(d, mo)
%A_SPAWNFLY  A cube arrives at its target spot and becomes a monster.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

d.mo_reactiontime(mo) = d.mo_reactiontime(mo) - 1;
if d.mo_reactiontime(mo) ~= 0
    return;     % still flying
end

targ = d.mo_target(mo);

% First spawn teleport fog.
fog = P_SpawnMobj(d, d.mo_x(targ), d.mo_y(targ), d.mo_z(targ), E.MT_SPAWNFIRE);
S_StartSound(d, fog, E.sfx_telept);

% Randomly select monster to spawn.
r = P_Random(d);

% Probability distribution (kind of :), decreasing likelihood.
if r < 50
    type = E.MT_TROOP;
elseif r < 90
    type = E.MT_SERGEANT;
elseif r < 120
    type = E.MT_SHADOWS;
elseif r < 130
    type = E.MT_PAIN;
elseif r < 160
    type = E.MT_HEAD;
elseif r < 162
    type = E.MT_VILE;
elseif r < 172
    type = E.MT_UNDEAD;
elseif r < 192
    type = E.MT_BABY;
elseif r < 222
    type = E.MT_FATSO;
elseif r < 246
    type = E.MT_KNIGHT;
else
    type = E.MT_BRUISER;
end

newmobj = P_SpawnMobj(d, d.mo_x(targ), d.mo_y(targ), d.mo_z(targ), type);
if P_LookForPlayers(d, newmobj, true)
    P_SetMobjState(d, newmobj, d.mi_seestate(type + 1));
end

% telefrag anything in this spot
P_TeleportMove(d, newmobj, d.mo_x(newmobj), d.mo_y(newmobj));

% remove self (i.e., cube).
P_RemoveMobj(d, mo);
end
