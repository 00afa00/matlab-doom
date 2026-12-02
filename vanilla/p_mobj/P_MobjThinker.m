function P_MobjThinker(d, mobj)
%P_MOBJTHINKER  One tic of a mobj: momentum, then its state.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% momentum movement
if d.mo_momx(mobj) ~= 0 || d.mo_momy(mobj) ~= 0 || bitand(d.mo_flags(mobj), E.MF_SKULLFLY)
    P_XYMovement(d, mobj);

    % C checks mobj->thinker.function.acv == (actionf_v)(-1) here: d.th_func(mobj) == -1.
    if d.th_func(mobj) == -1
        return;     % mobj was removed
    end
end
if d.mo_z(mobj) ~= d.mo_floorz(mobj) || d.mo_momz(mobj) ~= 0
    P_ZMovement(d, mobj);

    % C checks mobj->thinker.function.acv == (actionf_v)(-1) here: d.th_func(mobj) == -1.
    if d.th_func(mobj) == -1
        return;     % mobj was removed
    end
end

% cycle through states, calling action functions at transitions
if d.mo_tics(mobj) ~= -1
    d.mo_tics(mobj) = d.mo_tics(mobj) - 1;

    % you can cycle through multiple states in a tic
    if d.mo_tics(mobj) == 0
        if ~P_SetMobjState(d, mobj, d.st_nextstate(d.mo_state(mobj) + 1))
            return;     % freed itself
        end
    end
else
    % check for nightmare respawn
    if ~bitand(d.mo_flags(mobj), E.MF_COUNTKILL)
        return;
    end

    if ~d.respawnmonsters
        return;
    end

    d.mo_movecount(mobj) = d.mo_movecount(mobj) + 1;

    if d.mo_movecount(mobj) < 12 * 35
        return;
    end

    if bitand(d.leveltime, 31)
        return;
    end

    if P_Random(d) > 4
        return;
    end

    P_NightmareRespawn(d, mobj);
end
end

%% ======================= P_XYMovement =======================
function P_XYMovement(d, mo)
E = d.E;
MAXMOVE = 1966080;
STOPSPEED = 4096;       % 0x1000
FRICTION = 59392;       % 0xe800

if d.mo_momx(mo) == 0 && d.mo_momy(mo) == 0
    if bitand(d.mo_flags(mo), E.MF_SKULLFLY)
        % the skull slammed into something
        d.mo_flags(mo) = d.mo_flags(mo) - bitand(d.mo_flags(mo), E.MF_SKULLFLY);
        d.mo_momx(mo) = 0;
        d.mo_momy(mo) = 0;
        d.mo_momz(mo) = 0;

        P_SetMobjState(d, mo, d.mi_spawnstate(d.mo_type(mo) + 1));
    end
    return;
end

player = d.mo_player(mo);

if d.mo_momx(mo) > MAXMOVE
    d.mo_momx(mo) = MAXMOVE;
elseif d.mo_momx(mo) < -MAXMOVE
    d.mo_momx(mo) = -MAXMOVE;
end

if d.mo_momy(mo) > MAXMOVE
    d.mo_momy(mo) = MAXMOVE;
elseif d.mo_momy(mo) < -MAXMOVE
    d.mo_momy(mo) = -MAXMOVE;
end

xmove = d.mo_momx(mo);
ymove = d.mo_momy(mo);

while true
    if xmove > 983040 || ymove > 983040     % MAXMOVE/2
        % xmove/2 truncates and xmove >>= 1 rounds down. They differ when negative.
        ptryx = wrap32(d.mo_x(mo) + fix(xmove / 2));
        ptryy = wrap32(d.mo_y(mo) + fix(ymove / 2));
        xmove = floor(xmove / 2);
        ymove = floor(ymove / 2);
    else
        ptryx = wrap32(d.mo_x(mo) + xmove);
        ptryy = wrap32(d.mo_y(mo) + ymove);
        xmove = 0;
        ymove = 0;
    end

    if ~P_TryMove(d, mo, ptryx, ptryy)
        % blocked move
        if d.mo_player(mo) > 0
            % try to slide along it
            P_SlideMove(d, mo);
        elseif bitand(d.mo_flags(mo), E.MF_MISSILE)
            % explode a missile
            if d.ceilingline > 0 && d.ln_backsector(d.ceilingline) > 0 ...
                    && d.sec_ceilingpic(d.ln_backsector(d.ceilingline)) == d.skyflatnum
                % Hack to prevent missiles exploding against the sky.
                % Does not handle sky floors.
                P_RemoveMobj(d, mo);
                return;
            end
            P_ExplodeMissile(d, mo);
        else
            d.mo_momx(mo) = 0;
            d.mo_momy(mo) = 0;
        end
    end
    if xmove == 0 && ymove == 0
        break;
    end
end

% slow down
if player > 0 && bitand(d.pl_cheats(player), E.CF_NOMOMENTUM)
    % debug option for no sliding at all
    d.mo_momx(mo) = 0;
    d.mo_momy(mo) = 0;
    return;
end

if bitand(d.mo_flags(mo), E.MF_MISSILE + E.MF_SKULLFLY)
    return;     % no friction for missiles ever
end

if d.mo_z(mo) > d.mo_floorz(mo)
    return;     % no friction when airborne
end

if bitand(d.mo_flags(mo), E.MF_CORPSE)
    % do not stop sliding if halfway off a step with some momentum
    if d.mo_momx(mo) > 16384 || d.mo_momx(mo) < -16384 ...
            || d.mo_momy(mo) > 16384 || d.mo_momy(mo) < -16384
        if d.mo_floorz(mo) ~= d.sec_floorheight(d.ss_sector(d.mo_subsector(mo)))
            return;
        end
    end
end

if d.mo_momx(mo) > -STOPSPEED && d.mo_momx(mo) < STOPSPEED ...
        && d.mo_momy(mo) > -STOPSPEED && d.mo_momy(mo) < STOPSPEED ...
        && (player == 0 || (d.cmd_forwardmove(player) == 0 && d.cmd_sidemove(player) == 0))
    % if in a walking frame, stop moving
    if player > 0
        % player->mo, which need not be mo. The difference is unsigned in C.
        s = d.mo_state(d.pl_mo(player)) - E.S_PLAY_RUN1;
        if s >= 0 && s < 4
            P_SetMobjState(d, d.pl_mo(player), E.S_PLAY);
        end
    end

    d.mo_momx(mo) = 0;
    d.mo_momy(mo) = 0;
else
    d.mo_momx(mo) = FixedMul(d.mo_momx(mo), FRICTION);
    d.mo_momy(mo) = FixedMul(d.mo_momy(mo), FRICTION);
end
end

%% ======================= P_ZMovement =======================
function P_ZMovement(d, mo)
E = d.E;
FLOATSPEED = 262144;
GRAVITY = 65536;

% check for smooth step up
if d.mo_player(mo) > 0 && d.mo_z(mo) < d.mo_floorz(mo)
    p = d.mo_player(mo);
    d.pl_viewheight(p) = wrap32(d.pl_viewheight(p) - wrap32(d.mo_floorz(mo) - d.mo_z(mo)));

    d.pl_deltaviewheight(p) = floor(wrap32(E.VIEWHEIGHT - d.pl_viewheight(p)) / 8);
end

% adjust height
d.mo_z(mo) = wrap32(d.mo_z(mo) + d.mo_momz(mo));

if bitand(d.mo_flags(mo), E.MF_FLOAT) && d.mo_target(mo) > 0
    % float down towards target if too close
    if ~bitand(d.mo_flags(mo), E.MF_SKULLFLY) && ~bitand(d.mo_flags(mo), E.MF_INFLOAT)
        target = d.mo_target(mo);
        dist = P_AproxDistance(wrap32(d.mo_x(mo) - d.mo_x(target)), ...
            wrap32(d.mo_y(mo) - d.mo_y(target)));

        delta = wrap32(wrap32(d.mo_z(target) + floor(d.mo_height(mo) / 2)) - d.mo_z(mo));

        if delta < 0 && dist < wrap32(-wrap32(delta * 3))
            d.mo_z(mo) = wrap32(d.mo_z(mo) - FLOATSPEED);
        elseif delta > 0 && dist < wrap32(delta * 3)
            d.mo_z(mo) = wrap32(d.mo_z(mo) + FLOATSPEED);
        end
    end
end

% clip movement
if d.mo_z(mo) <= d.mo_floorz(mo)
    % hit the floor

    % Note (id): somebody left this after the setting momz to 0, kinda useless there.
    if bitand(d.mo_flags(mo), E.MF_SKULLFLY)
        % the skull slammed into something
        d.mo_momz(mo) = wrap32(-d.mo_momz(mo));
    end

    if d.mo_momz(mo) < 0
        if d.mo_player(mo) > 0 && d.mo_momz(mo) < -GRAVITY * 8
            % Squat down. Decrease viewheight for a moment after hitting the
            % ground (hard), and utter appropriate sound.
            d.pl_deltaviewheight(d.mo_player(mo)) = floor(d.mo_momz(mo) / 8);
            S_StartSound(d, mo, E.sfx_oof);
        end
        d.mo_momz(mo) = 0;
    end
    d.mo_z(mo) = d.mo_floorz(mo);

    if bitand(d.mo_flags(mo), E.MF_MISSILE) && ~bitand(d.mo_flags(mo), E.MF_NOCLIP)
        P_ExplodeMissile(d, mo);
        return;
    end
elseif ~bitand(d.mo_flags(mo), E.MF_NOGRAVITY)
    if d.mo_momz(mo) == 0
        d.mo_momz(mo) = -GRAVITY * 2;
    else
        d.mo_momz(mo) = wrap32(d.mo_momz(mo) - GRAVITY);
    end
end

if wrap32(d.mo_z(mo) + d.mo_height(mo)) > d.mo_ceilingz(mo)
    % hit the ceiling
    if d.mo_momz(mo) > 0
        d.mo_momz(mo) = 0;
    end
    d.mo_z(mo) = wrap32(d.mo_ceilingz(mo) - d.mo_height(mo));

    if bitand(d.mo_flags(mo), E.MF_SKULLFLY)
        % the skull slammed into something
        d.mo_momz(mo) = wrap32(-d.mo_momz(mo));
    end

    if bitand(d.mo_flags(mo), E.MF_MISSILE) && ~bitand(d.mo_flags(mo), E.MF_NOCLIP)
        P_ExplodeMissile(d, mo);
        return;
    end
end
end

%% ======================= P_NightmareRespawn =======================
function P_NightmareRespawn(d, mobj)
E = d.E;
x = d.mo_spawn_x(mobj) * 65536;
y = d.mo_spawn_y(mobj) * 65536;

% something is occupying its position?
if ~P_CheckPosition(d, mobj, x, y)
    return;     % no respawn
end

% spawn a teleport fog at old spot because of removal of the body?
mo = P_SpawnMobj(d, d.mo_x(mobj), d.mo_y(mobj), ...
    d.sec_floorheight(d.ss_sector(d.mo_subsector(mobj))), E.MT_TFOG);
% initiate teleport sound
S_StartSound(d, mo, E.sfx_telept);

% spawn a teleport fog at the new spot
ss = R_PointInSubsector(d, x, y);

mo = P_SpawnMobj(d, x, y, d.sec_floorheight(d.ss_sector(ss)), E.MT_TFOG);

S_StartSound(d, mo, E.sfx_telept);

% spawn it
if bitand(d.mi_flags(d.mo_type(mobj) + 1), E.MF_SPAWNCEILING)
    z = E.ONCEILINGZ;
else
    z = E.ONFLOORZ;
end

% inherit attributes from deceased one
mo = P_SpawnMobj(d, x, y, z, d.mo_type(mobj));
d.mo_spawn_x(mo) = d.mo_spawn_x(mobj);
d.mo_spawn_y(mo) = d.mo_spawn_y(mobj);
d.mo_spawn_angle(mo) = d.mo_spawn_angle(mobj);
d.mo_spawn_type(mo) = d.mo_spawn_type(mobj);
d.mo_spawn_options(mo) = d.mo_spawn_options(mobj);
d.mo_angle(mo) = mod(E.ANG45 * fix(d.mo_spawn_angle(mobj) / 45), 4294967296);

% options is a short in C and may be negative, which bitand does not accept.
if bitand(mod(d.mo_spawn_options(mobj), 65536), E.MTF_AMBUSH)
    d.mo_flags(mo) = bitor(d.mo_flags(mo), E.MF_AMBUSH);
end

d.mo_reactiontime(mo) = 18;

% remove the old monster
P_RemoveMobj(d, mobj);
end
