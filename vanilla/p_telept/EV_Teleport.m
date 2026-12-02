function rtn = EV_Teleport(d, line, side, thing)
%EV_TELEPORT  Teleport a thing to the teleport man in a sector of the line's tag.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% don't teleport missiles
if bitand(d.mo_flags(thing), E.MF_MISSILE)
    rtn = 0;
    return;
end

% Don't teleport if hit back of line,
%  so you can get out of teleporter.
if side == 1
    rtn = 0;
    return;
end

tag = d.ln_tag(line);
for i = 1:d.numsectors
    if d.sec_tag(i) == tag
        thinker = d.th_next(1);
        while thinker ~= 1
            m = thinker;
            thinker = d.th_next(thinker);

            % not a mobj
            if d.th_func(m) ~= 1
                continue;
            end

            % not a teleportman
            if d.mo_type(m) ~= E.MT_TELEPORTMAN
                continue;
            end

            sector = d.ss_sector(d.mo_subsector(m));
            % wrong sector
            if sector ~= i
                continue;
            end

            oldx = d.mo_x(thing);
            oldy = d.mo_y(thing);
            oldz = d.mo_z(thing);

            if ~P_TeleportMove(d, thing, d.mo_x(m), d.mo_y(m))
                rtn = 0;
                return;
            end

            d.mo_z(thing) = d.mo_floorz(thing); % fixme: not needed?
            if d.mo_player(thing) ~= 0
                d.pl_viewz(d.mo_player(thing)) = wrap32(d.mo_z(thing) + d.pl_viewheight(d.mo_player(thing)));
            end

            % spawn teleport fog at source and destination
            fog = P_SpawnMobj(d, oldx, oldy, oldz, E.MT_TFOG);
            S_StartSound(d, fog, E.sfx_telept);
            an = floor(d.mo_angle(m) / 524288);
            fog = P_SpawnMobj(d, wrap32(d.mo_x(m) + 20 * d.finecosine(an + 1)), ...
                wrap32(d.mo_y(m) + 20 * d.finesine(an + 1)), d.mo_z(thing), E.MT_TFOG);

            % emit sound, where?
            S_StartSound(d, fog, E.sfx_telept);

            % don't move for a bit
            if d.mo_player(thing) ~= 0
                d.mo_reactiontime(thing) = 18;
            end

            d.mo_angle(thing) = d.mo_angle(m);
            d.mo_momx(thing) = 0;
            d.mo_momy(thing) = 0;
            d.mo_momz(thing) = 0;
            rtn = 1;
            return;
        end
    end
end
rtn = 0;
end
