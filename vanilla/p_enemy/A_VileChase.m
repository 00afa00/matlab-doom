function A_VileChase(d, actor)
%A_VILECHASE  Check for ressurecting a body, otherwise chase as normal.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
MAXRADIUS2 = 4194304;       % MAXRADIUS*2

if d.mo_movedir(actor) ~= E.DI_NODIR
    % check for corpses to raise
    speed = d.mi_speed(d.mo_type(actor) + 1);
    d.viletryx = wrap32(d.mo_x(actor) + speed * d.xspeed(d.mo_movedir(actor) + 1));
    d.viletryy = wrap32(d.mo_y(actor) + speed * d.yspeed(d.mo_movedir(actor) + 1));

    xl = floor(wrap32(d.viletryx - d.bmaporgx - MAXRADIUS2) / 8388608);
    xh = floor(wrap32(d.viletryx - d.bmaporgx + MAXRADIUS2) / 8388608);
    yl = floor(wrap32(d.viletryy - d.bmaporgy - MAXRADIUS2) / 8388608);
    yh = floor(wrap32(d.viletryy - d.bmaporgy + MAXRADIUS2) / 8388608);

    d.vileobj = actor;
    for bx = xl:xh
        for by = yl:yh
            % Call PIT_VileCheck to check whether object is a corpse that can be raised.
            if ~P_BlockThingsIterator(d, bx, by, @PIT_VileCheck)
                % got one!
                temp = d.mo_target(actor);
                d.mo_target(actor) = d.corpsehit;
                A_FaceTarget(d, actor);
                d.mo_target(actor) = temp;

                P_SetMobjState(d, actor, E.S_VILE_HEAL1);
                S_StartSound(d, d.corpsehit, E.sfx_slop);
                info = d.mo_type(d.corpsehit) + 1;

                P_SetMobjState(d, d.corpsehit, d.mi_raisestate(info));
                d.mo_height(d.corpsehit) = wrap32(d.mo_height(d.corpsehit) * 4);
                d.mo_flags(d.corpsehit) = d.mi_flags(info);
                d.mo_health(d.corpsehit) = d.mi_spawnhealth(info);
                d.mo_target(d.corpsehit) = 0;

                return;
            end
        end
    end
end

% Return to normal attack.
A_Chase(d, actor);
end

%% ======================= PIT_VileCheck =======================
function r = PIT_VileCheck(d, thing)
% Detect a corpse that could be raised.
E = d.E;

if ~bitand(d.mo_flags(thing), E.MF_CORPSE)
    r = true;       % not a monster
    return;
end

if d.mo_tics(thing) ~= -1
    r = true;       % not lying still yet
    return;
end

info = d.mo_type(thing) + 1;
if d.mi_raisestate(info) == 0
    r = true;       % monster doesn't have a raise state
    return;
end

maxdist = d.mi_radius(info) + d.mi_radius(E.MT_VILE + 1);

if wrap32(abs(wrap32(d.mo_x(thing) - d.viletryx))) > maxdist ...
        || wrap32(abs(wrap32(d.mo_y(thing) - d.viletryy))) > maxdist
    r = true;       % not actually touching
    return;
end

d.corpsehit = thing;
d.mo_momx(d.corpsehit) = 0;
d.mo_momy(d.corpsehit) = 0;
d.mo_height(d.corpsehit) = wrap32(d.mo_height(d.corpsehit) * 4);
check = P_CheckPosition(d, d.corpsehit, d.mo_x(d.corpsehit), d.mo_y(d.corpsehit));
d.mo_height(d.corpsehit) = floor(d.mo_height(d.corpsehit) / 4);

if ~check
    r = true;       % doesn't fit here
    return;
end

r = false;          % got one, so stop checking
end
