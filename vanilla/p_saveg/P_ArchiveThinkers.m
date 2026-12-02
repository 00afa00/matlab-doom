function P_ArchiveThinkers(d)
%P_ARCHIVETHINKERS  Every mobj, in thinker order. tc_mobj is 1 and tc_end 0.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

t = d.th_next(1);
while t ~= 1
    if d.th_func(t) == d.E.TH_MOBJ
        saveg_put(d, [1, t, d.mo_x(t), d.mo_y(t), d.mo_z(t), d.mo_angle(t), d.mo_sprite(t), d.mo_frame(t), ...
            d.mo_radius(t), d.mo_height(t), d.mo_momx(t), d.mo_momy(t), d.mo_momz(t), d.mo_validcount(t), ...
            d.mo_type(t), d.mo_tics(t), d.mo_state(t), d.mo_flags(t), d.mo_health(t), d.mo_movedir(t), ...
            d.mo_movecount(t), d.mo_reactiontime(t), d.mo_threshold(t), d.mo_player(t), d.mo_lastlook(t), ...
            d.mo_spawn_x(t), d.mo_spawn_y(t), d.mo_spawn_angle(t), d.mo_spawn_type(t), d.mo_spawn_options(t), ...
            d.mo_tracer(t)]);
    end
    t = d.th_next(t);
end
% add a terminating marker
saveg_put(d, 0);
end
