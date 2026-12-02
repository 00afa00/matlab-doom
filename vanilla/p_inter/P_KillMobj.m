function P_KillMobj(d, source, target)
%P_KILLMOBJ  Make a mobj a corpse, count the kill, and drop its item.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
mask = bitor(bitor(E.MF_SHOOTABLE, E.MF_FLOAT), E.MF_SKULLFLY);
d.mo_flags(target) = d.mo_flags(target) - bitand(d.mo_flags(target), mask);

if d.mo_type(target) ~= E.MT_SKULL
    d.mo_flags(target) = d.mo_flags(target) - bitand(d.mo_flags(target), E.MF_NOGRAVITY);
end

d.mo_flags(target) = bitor(d.mo_flags(target), bitor(E.MF_CORPSE, E.MF_DROPOFF));
d.mo_height(target) = floor(d.mo_height(target) / 4);

if source > 0 && d.mo_player(source) > 0
    % count for intermission
    if bitand(d.mo_flags(target), E.MF_COUNTKILL)
        d.pl_killcount(d.mo_player(source)) = d.pl_killcount(d.mo_player(source)) + 1;
    end

    if d.mo_player(target) > 0
        d.pl_frags(d.mo_player(source), d.mo_player(target)) = ...
            d.pl_frags(d.mo_player(source), d.mo_player(target)) + 1;
    end
elseif ~d.netgame && bitand(d.mo_flags(target), E.MF_COUNTKILL)
    % count all monster deaths,
    % even those caused by other monsters
    d.pl_killcount(1) = d.pl_killcount(1) + 1;
end

if d.mo_player(target) > 0
    tp = d.mo_player(target);
    % count environment kills against you
    if ~source
        d.pl_frags(tp, tp) = d.pl_frags(tp, tp) + 1;
    end

    d.mo_flags(target) = d.mo_flags(target) - bitand(d.mo_flags(target), E.MF_SOLID);
    d.pl_playerstate(tp) = E.PST_DEAD;
    P_DropWeapon(d, tp);

    if tp == d.consoleplayer && d.automapactive
        % don't die in auto map,
        % switch view prior to dying
        AM_Stop(d);
    end
end

type = d.mo_type(target);
if d.mo_health(target) < -d.mi_spawnhealth(type + 1) && d.mi_xdeathstate(type + 1)
    P_SetMobjState(d, target, d.mi_xdeathstate(type + 1));
else
    P_SetMobjState(d, target, d.mi_deathstate(type + 1));
end
d.mo_tics(target) = d.mo_tics(target) - bitand(P_Random(d), 3);

if d.mo_tics(target) < 1
    d.mo_tics(target) = 1;
end

% Drop stuff.
% This determines the kind of object spawned
% during the death frame of a thing.
switch d.mo_type(target)
    case {E.MT_WOLFSS, E.MT_POSSESSED}
        item = E.MT_CLIP;

    case E.MT_SHOTGUY
        item = E.MT_SHOTGUN;

    case E.MT_CHAINGUY
        item = E.MT_CHAINGUN;

    otherwise
        return;
end

mo = P_SpawnMobj(d, d.mo_x(target), d.mo_y(target), E.ONFLOORZ, item);
d.mo_flags(mo) = bitor(d.mo_flags(mo), E.MF_DROPPED);    % special versions of items
end
