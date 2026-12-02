function A_Chase(d, actor)
%A_CHASE  The actor has a melee attack, so it tries to close as fast as possible.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
info = d.mo_type(actor) + 1;

if d.mo_reactiontime(actor) ~= 0
    d.mo_reactiontime(actor) = d.mo_reactiontime(actor) - 1;
end

% modify target threshold
if d.mo_threshold(actor) ~= 0
    if d.mo_target(actor) == 0 || d.mo_health(d.mo_target(actor)) <= 0
        d.mo_threshold(actor) = 0;
    else
        d.mo_threshold(actor) = d.mo_threshold(actor) - 1;
    end
end

% turn towards movement direction if not there yet
if d.mo_movedir(actor) < 8
    d.mo_angle(actor) = bitand(d.mo_angle(actor), 3758096384);     % 7<<29
    delta = wrap32(d.mo_angle(actor) - d.mo_movedir(actor) * 536870912);

    if delta > 0
        d.mo_angle(actor) = mod(d.mo_angle(actor) - 536870912, 4294967296);    % ANG90/2
    elseif delta < 0
        d.mo_angle(actor) = mod(d.mo_angle(actor) + 536870912, 4294967296);
    end
end

if d.mo_target(actor) == 0 || ~bitand(d.mo_flags(d.mo_target(actor)), E.MF_SHOOTABLE)
    % look for a new target
    if P_LookForPlayers(d, actor, true)
        return;     % got a new target
    end

    P_SetMobjState(d, actor, d.mi_spawnstate(info));
    return;
end

% do not attack twice in a row
if bitand(d.mo_flags(actor), E.MF_JUSTATTACKED)
    d.mo_flags(actor) = d.mo_flags(actor) - bitand(d.mo_flags(actor), E.MF_JUSTATTACKED);
    if d.gameskill ~= E.sk_nightmare && ~d.fastparm
        P_NewChaseDir(d, actor);
    end
    return;
end

% check for melee attack
if d.mi_meleestate(info) ~= 0 && P_CheckMeleeRange(d, actor)
    if d.mi_attacksound(info)
        S_StartSound(d, actor, d.mi_attacksound(info));
    end

    P_SetMobjState(d, actor, d.mi_meleestate(info));
    return;
end

% check for missile attack
if d.mi_missilestate(info) ~= 0
    % C's goto nomissile is the failure of this condition or of the range check.
    if ~(d.gameskill < E.sk_nightmare && ~d.fastparm && d.mo_movecount(actor) ~= 0)
        if P_CheckMissileRange(d, actor)
            P_SetMobjState(d, actor, d.mi_missilestate(info));
            d.mo_flags(actor) = bitor(d.mo_flags(actor), E.MF_JUSTATTACKED);
            return;
        end
    end
end

% nomissile:
% possibly choose another target
if d.netgame && d.mo_threshold(actor) == 0 && ~P_CheckSight(d, actor, d.mo_target(actor))
    if P_LookForPlayers(d, actor, true)
        return;     % got a new target
    end
end

% chase towards player
d.mo_movecount(actor) = d.mo_movecount(actor) - 1;
if d.mo_movecount(actor) < 0 || ~P_Move(d, actor)
    P_NewChaseDir(d, actor);
end

% make active sound
if d.mi_activesound(info) ~= 0 && P_Random(d) < 3
    S_StartSound(d, actor, d.mi_activesound(info));
end
end

%% ======================= P_CheckMissileRange =======================
function r = P_CheckMissileRange(d, actor)
E = d.E;

if ~P_CheckSight(d, actor, d.mo_target(actor))
    r = false;
    return;
end

if bitand(d.mo_flags(actor), E.MF_JUSTHIT)
    % the target just hit the enemy, so fight back!
    d.mo_flags(actor) = d.mo_flags(actor) - bitand(d.mo_flags(actor), E.MF_JUSTHIT);
    r = true;
    return;
end

if d.mo_reactiontime(actor) ~= 0
    r = false;      % do not attack yet
    return;
end

% OPTIMIZE: get this from a global checksight
target = d.mo_target(actor);
dist = wrap32(P_AproxDistance(wrap32(d.mo_x(actor) - d.mo_x(target)), ...
    wrap32(d.mo_y(actor) - d.mo_y(target))) - 4194304);    % 64*FRACUNIT

if d.mi_meleestate(d.mo_type(actor) + 1) == 0
    dist = wrap32(dist - 8388608);     % no melee attack, so fire more
end

dist = floor(dist / 65536);

if d.mo_type(actor) == E.MT_VILE
    if dist > 14 * 64
        r = false;  % too far away
        return;
    end
end

if d.mo_type(actor) == E.MT_UNDEAD
    if dist < 196
        r = false;  % close for fist attack
        return;
    end
    dist = floor(dist / 2);
end

if d.mo_type(actor) == E.MT_CYBORG || d.mo_type(actor) == E.MT_SPIDER ...
        || d.mo_type(actor) == E.MT_SKULL
    dist = floor(dist / 2);
end

if dist > 200
    dist = 200;
end

if d.mo_type(actor) == E.MT_CYBORG && dist > 160
    dist = 160;
end

if P_Random(d) < dist
    r = false;
    return;
end

r = true;
end

%% ======================= P_Move =======================
function r = P_Move(d, actor)
% Move in the current direction, returns false if the move is blocked.
E = d.E;
FLOATSPEED = 262144;

if d.mo_movedir(actor) == E.DI_NODIR
    r = false;
    return;
end

if d.mo_movedir(actor) < 0 || d.mo_movedir(actor) >= 8
    error('doom:P_Move', 'Weird actor->movedir!');
end

speed = d.mi_speed(d.mo_type(actor) + 1);
tryx = wrap32(d.mo_x(actor) + speed * d.xspeed(d.mo_movedir(actor) + 1));
tryy = wrap32(d.mo_y(actor) + speed * d.yspeed(d.mo_movedir(actor) + 1));

try_ok = P_TryMove(d, actor, tryx, tryy);

if ~try_ok
    % open any specials
    if bitand(d.mo_flags(actor), E.MF_FLOAT) && d.floatok
        % must adjust height
        if d.mo_z(actor) < d.tmfloorz
            d.mo_z(actor) = wrap32(d.mo_z(actor) + FLOATSPEED);
        else
            d.mo_z(actor) = wrap32(d.mo_z(actor) - FLOATSPEED);
        end

        d.mo_flags(actor) = bitor(d.mo_flags(actor), E.MF_INFLOAT);
        r = true;
        return;
    end

    if d.numspechit == 0
        r = false;
        return;
    end

    d.mo_movedir(actor) = E.DI_NODIR;
    good = false;
    % while (numspechit--): the count ends at -1, as in C.
    while true
        n = d.numspechit;
        d.numspechit = n - 1;
        if n == 0
            break;
        end
        ld = d.spechit(d.numspechit + 1);
        % if the special is not a door that can be opened, return false
        if P_UseSpecialLine(d, actor, ld, 0)
            good = true;
        end
    end
    r = good;
    return;
else
    d.mo_flags(actor) = d.mo_flags(actor) - bitand(d.mo_flags(actor), E.MF_INFLOAT);
end

if ~bitand(d.mo_flags(actor), E.MF_FLOAT)
    d.mo_z(actor) = d.mo_floorz(actor);
end
r = true;
end

%% ======================= P_TryWalk =======================
function r = P_TryWalk(d, actor)
% Attempts to move the actor on in its current direction. If blocked by a wall or an actor
% returns false. If the move is clear, or blocked only by a door, returns true. If a door
% is in the way, an OpenDoor call is made to start it opening.
if ~P_Move(d, actor)
    r = false;
    return;
end

d.mo_movecount(actor) = bitand(P_Random(d), 15);
r = true;
end

%% ======================= P_NewChaseDir =======================
function P_NewChaseDir(d, actor)
E = d.E;
DI_NODIR = E.DI_NODIR;
% opposite[] and diags[], as the C numbers of DI_*.
opposite = [E.DI_WEST, E.DI_SOUTHWEST, E.DI_SOUTH, E.DI_SOUTHEAST, ...
    E.DI_EAST, E.DI_NORTHEAST, E.DI_NORTH, E.DI_NORTHWEST, E.DI_NODIR];
diags = [E.DI_NORTHWEST, E.DI_NORTHEAST, E.DI_SOUTHWEST, E.DI_SOUTHEAST];

if d.mo_target(actor) == 0
    error('doom:P_NewChaseDir', 'P_NewChaseDir: called with no target');
end

olddir = d.mo_movedir(actor);
turnaround = opposite(olddir + 1);

deltax = wrap32(d.mo_x(d.mo_target(actor)) - d.mo_x(actor));
deltay = wrap32(d.mo_y(d.mo_target(actor)) - d.mo_y(actor));

if deltax > 655360
    d1 = E.DI_EAST;
elseif deltax < -655360
    d1 = E.DI_WEST;
else
    d1 = DI_NODIR;
end

if deltay < -655360
    d2 = E.DI_SOUTH;
elseif deltay > 655360
    d2 = E.DI_NORTH;
else
    d2 = DI_NODIR;
end

% try direct route
if d1 ~= DI_NODIR && d2 ~= DI_NODIR
    d.mo_movedir(actor) = diags((deltay < 0) * 2 + (deltax > 0) + 1);
    if d.mo_movedir(actor) ~= turnaround && P_TryWalk(d, actor)
        return;
    end
end

% try other directions
if P_Random(d) > 200 || wrap32(abs(deltay)) > wrap32(abs(deltax))
    tdir = d1;
    d1 = d2;
    d2 = tdir;
end

if d1 == turnaround
    d1 = DI_NODIR;
end
if d2 == turnaround
    d2 = DI_NODIR;
end

if d1 ~= DI_NODIR
    d.mo_movedir(actor) = d1;
    if P_TryWalk(d, actor)
        % either moved forward or attacked
        return;
    end
end

if d2 ~= DI_NODIR
    d.mo_movedir(actor) = d2;

    if P_TryWalk(d, actor)
        return;
    end
end

% there is no direct path to the player, so pick another direction.
if olddir ~= DI_NODIR
    d.mo_movedir(actor) = olddir;

    if P_TryWalk(d, actor)
        return;
    end
end

% randomly determine direction of search
if bitand(P_Random(d), 1)
    for tdir = E.DI_EAST:E.DI_SOUTHEAST
        if tdir ~= turnaround
            d.mo_movedir(actor) = tdir;

            if P_TryWalk(d, actor)
                return;
            end
        end
    end
else
    for tdir = E.DI_SOUTHEAST:-1:E.DI_EAST
        if tdir ~= turnaround
            d.mo_movedir(actor) = tdir;

            if P_TryWalk(d, actor)
                return;
            end
        end
    end
end

if turnaround ~= DI_NODIR
    d.mo_movedir(actor) = turnaround;
    if P_TryWalk(d, actor)
        return;
    end
end

d.mo_movedir(actor) = DI_NODIR;     % can not move
end
