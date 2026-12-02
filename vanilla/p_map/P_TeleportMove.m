function r = P_TeleportMove(d, thing, x, y)
%P_TELEPORTMOVE  Moves a thing to x, y, killing anything occupying the position.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.tmthing = thing;
d.tmflags = d.mo_flags(thing);

d.tmx = x;
d.tmy = y;

radius = d.mo_radius(d.tmthing);
d.tmbbox(1) = wrap32(y + radius);   % BOXTOP
d.tmbbox(2) = wrap32(y - radius);   % BOXBOTTOM
d.tmbbox(4) = wrap32(x + radius);   % BOXRIGHT
d.tmbbox(3) = wrap32(x - radius);   % BOXLEFT

newsubsec = R_PointInSubsector(d, x, y);
d.ceilingline = 0;

% The base floor/ceiling is from the subsector that contains the point.
% Any contacted lines the step closer together will adjust them.
sec = d.ss_sector(newsubsec);
d.tmdropoffz = d.sec_floorheight(sec);
d.tmfloorz = d.tmdropoffz;
d.tmceilingz = d.sec_ceilingheight(sec);

d.validcount = d.validcount + 1;
d.numspechit = 0;

% stomp on any things contacted. MAXRADIUS is 2097152.
xl = floor(wrap32(d.tmbbox(3) - d.bmaporgx - 2097152) / 8388608);
xh = floor(wrap32(d.tmbbox(4) - d.bmaporgx + 2097152) / 8388608);
yl = floor(wrap32(d.tmbbox(2) - d.bmaporgy - 2097152) / 8388608);
yh = floor(wrap32(d.tmbbox(1) - d.bmaporgy + 2097152) / 8388608);

for bx = xl:xh
    for by = yl:yh
        if ~P_BlockThingsIterator(d, bx, by, @PIT_StompThing)
            r = false;
            return;
        end
    end
end

% the move is ok, so link the thing into its new position
P_UnsetThingPosition(d, thing);

d.mo_floorz(thing) = d.tmfloorz;
d.mo_ceilingz(thing) = d.tmceilingz;
d.mo_x(thing) = x;
d.mo_y(thing) = y;

P_SetThingPosition(d, thing);

r = true;
end

function r = PIT_StompThing(d, thing)
%PIT_STOMPTHING  Kills a shootable thing in the way of a teleport.
if bitand(d.mo_flags(thing), d.E.MF_SHOOTABLE) == 0
    r = true;
    return;
end
tm = d.tmthing;
blockdist = wrap32(d.mo_radius(thing) + d.mo_radius(tm));
if wrap32(abs(wrap32(d.mo_x(thing) - d.tmx))) >= blockdist ...
        || wrap32(abs(wrap32(d.mo_y(thing) - d.tmy))) >= blockdist
    % didn't hit it
    r = true;
    return;
end
% don't clip against self
if thing == tm
    r = true;
    return;
end
% monsters don't stomp things except on boss level
if d.mo_player(tm) == 0 && d.gamemap ~= 30
    r = false;
    return;
end
P_DamageMobj(d, thing, tm, tm, 10000);
r = true;
end
