function mobj = P_SpawnMobj(d, x, y, z, type)
%P_SPAWNMOBJ  Create a mobj of a type at a point and add its thinker. Returns its id.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
i = type + 1;

mobj = d.newThinker();

% C's memset. The ids are not reused within a level, but they start again on the next one.
d.mo_z(mobj) = 0;
d.mo_snext(mobj) = 0;
d.mo_sprev(mobj) = 0;
d.mo_angle(mobj) = 0;
d.mo_bnext(mobj) = 0;
d.mo_bprev(mobj) = 0;
d.mo_subsector(mobj) = 0;
d.mo_floorz(mobj) = 0;
d.mo_ceilingz(mobj) = 0;
d.mo_momx(mobj) = 0;
d.mo_momy(mobj) = 0;
d.mo_momz(mobj) = 0;
d.mo_validcount(mobj) = 0;
d.mo_movedir(mobj) = 0;
d.mo_movecount(mobj) = 0;
d.mo_target(mobj) = 0;
d.mo_reactiontime(mobj) = 0;
d.mo_threshold(mobj) = 0;
d.mo_player(mobj) = 0;
d.mo_tracer(mobj) = 0;
d.mo_spawn_x(mobj) = 0;
d.mo_spawn_y(mobj) = 0;
d.mo_spawn_angle(mobj) = 0;
d.mo_spawn_type(mobj) = 0;
d.mo_spawn_options(mobj) = 0;

d.mo_type(mobj) = type;
d.mo_x(mobj) = x;
d.mo_y(mobj) = y;
d.mo_radius(mobj) = d.mi_radius(i);
d.mo_height(mobj) = d.mi_height(i);
d.mo_flags(mobj) = d.mi_flags(i);
d.mo_health(mobj) = d.mi_spawnhealth(i);

if d.gameskill ~= E.sk_nightmare
    d.mo_reactiontime(mobj) = d.mi_reactiontime(i);
end

d.mo_lastlook(mobj) = mod(P_Random(d), E.MAXPLAYERS);
% do not set the state with P_SetMobjState, because action routines can not be called yet
st = d.mi_spawnstate(i);

d.mo_state(mobj) = st;
d.mo_tics(mobj) = d.st_tics(st + 1);
d.mo_sprite(mobj) = d.st_sprite(st + 1);
d.mo_frame(mobj) = d.st_frame(st + 1);

% set subsector and/or block links
P_SetThingPosition(d, mobj);

sector = d.ss_sector(d.mo_subsector(mobj));
d.mo_floorz(mobj) = d.sec_floorheight(sector);
d.mo_ceilingz(mobj) = d.sec_ceilingheight(sector);

if z == E.ONFLOORZ
    d.mo_z(mobj) = d.mo_floorz(mobj);
elseif z == E.ONCEILINGZ
    d.mo_z(mobj) = wrap32(d.mo_ceilingz(mobj) - d.mi_height(i));
else
    d.mo_z(mobj) = z;
end

P_AddThinker(d, mobj, E.TH_MOBJ);
end
