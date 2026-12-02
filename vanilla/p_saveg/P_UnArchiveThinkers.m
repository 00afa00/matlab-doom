function P_UnArchiveThinkers(d)
%P_UNARCHIVETHINKERS  Replace all thinkers by the saved mobjs. target is dropped, as in C. C's
%   tracer stays a pointer into memory of the old game: here it finds the same thing again.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
% remove all the current thinkers
t = d.th_next(1);
while t ~= 1
    nxt = d.th_next(t);
    if d.th_func(t) == E.TH_MOBJ
        P_RemoveMobj(d, t);
    end
    t = nxt;
end
P_InitThinkers(d);

% read in saved thinkers
oldids = [];
newids = [];
while true
    tclass = saveg_get(d, 1);
    switch tclass
        case 0
            break;
        case 1
            v = saveg_get(d, 30);
            mobj = d.newThinker();
            oldids(end + 1) = v(1); %#ok<AGROW>
            newids(end + 1) = mobj; %#ok<AGROW>
            d.mo_x(mobj) = v(2);
            d.mo_y(mobj) = v(3);
            d.mo_z(mobj) = v(4);
            d.mo_angle(mobj) = v(5);
            d.mo_sprite(mobj) = v(6);
            d.mo_frame(mobj) = v(7);
            d.mo_radius(mobj) = v(8);
            d.mo_height(mobj) = v(9);
            d.mo_momx(mobj) = v(10);
            d.mo_momy(mobj) = v(11);
            d.mo_momz(mobj) = v(12);
            d.mo_validcount(mobj) = v(13);
            d.mo_type(mobj) = v(14);
            d.mo_tics(mobj) = v(15);
            d.mo_state(mobj) = v(16);
            d.mo_flags(mobj) = v(17);
            d.mo_health(mobj) = v(18);
            d.mo_movedir(mobj) = v(19);
            d.mo_movecount(mobj) = v(20);
            d.mo_target(mobj) = 0;
            d.mo_reactiontime(mobj) = v(21);
            d.mo_threshold(mobj) = v(22);
            d.mo_player(mobj) = v(23);
            d.mo_lastlook(mobj) = v(24);
            d.mo_spawn_x(mobj) = v(25);
            d.mo_spawn_y(mobj) = v(26);
            d.mo_spawn_angle(mobj) = v(27);
            d.mo_spawn_type(mobj) = v(28);
            d.mo_spawn_options(mobj) = v(29);
            d.mo_tracer(mobj) = v(30);
            d.mo_snext(mobj) = 0;
            d.mo_sprev(mobj) = 0;
            d.mo_bnext(mobj) = 0;
            d.mo_bprev(mobj) = 0;
            if d.mo_player(mobj) > 0
                d.pl_mo(d.mo_player(mobj)) = mobj;
            end
            P_SetThingPosition(d, mobj);
            sec = d.ss_sector(d.mo_subsector(mobj));
            d.mo_floorz(mobj) = d.sec_floorheight(sec);
            d.mo_ceilingz(mobj) = d.sec_ceilingheight(sec);
            P_AddThinker(d, mobj, E.TH_MOBJ);
        otherwise
            error('doom:P_UnArchiveThinkers', 'Unknown tclass %d in savegame', tclass);
    end
end

for k = 1:numel(newids)
    old = d.mo_tracer(newids(k));
    if old > 0
        j = find(oldids == old, 1);
        if isempty(j)
            d.mo_tracer(newids(k)) = 0;
        else
            d.mo_tracer(newids(k)) = newids(j);
        end
    end
end
end
