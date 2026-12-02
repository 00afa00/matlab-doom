function r = P_CheckPosition(d, thing, x, y)
%P_CHECKPOSITION  Whether a thing could be at x, y. Sets tmfloorz, tmceilingz and so on.
%   This is purely informative, nothing is modified (except things picked up).
%   thing may be valid or invalid, and x, y need not be related to its position.
%   During: special things are touched if MF_PICKUP.
%   Out: tmfloorz, tmceilingz, tmdropoffz (the lowest point contacted, monsters won't
%   move to a dropoff), spechit and numspechit.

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

% The base floor / ceiling is from the subsector that contains the point.
% Any contacted lines the step closer together will adjust them.
sec = d.ss_sector(newsubsec);
d.tmdropoffz = d.sec_floorheight(sec);
d.tmfloorz = d.tmdropoffz;
d.tmceilingz = d.sec_ceilingheight(sec);

d.validcount = d.validcount + 1;
d.numspechit = 0;

if bitand(d.tmflags, d.E.MF_NOCLIP) ~= 0
    r = true;
    return;
end

% Check things first, possibly picking things up. The bounding box is extended by
% MAXRADIUS (2097152) because mobjs are grouped into mapblocks based on their origin
% point, and can overlap into adjacent blocks by up to MAXRADIUS units.
xl = floor(wrap32(d.tmbbox(3) - d.bmaporgx - 2097152) / 8388608);
xh = floor(wrap32(d.tmbbox(4) - d.bmaporgx + 2097152) / 8388608);
yl = floor(wrap32(d.tmbbox(2) - d.bmaporgy - 2097152) / 8388608);
yh = floor(wrap32(d.tmbbox(1) - d.bmaporgy + 2097152) / 8388608);

for bx = xl:xh
    for by = yl:yh
        if ~P_BlockThingsIterator(d, bx, by, @PIT_CheckThing)
            r = false;
            return;
        end
    end
end

% check lines
xl = floor(wrap32(d.tmbbox(3) - d.bmaporgx) / 8388608);
xh = floor(wrap32(d.tmbbox(4) - d.bmaporgx) / 8388608);
yl = floor(wrap32(d.tmbbox(2) - d.bmaporgy) / 8388608);
yh = floor(wrap32(d.tmbbox(1) - d.bmaporgy) / 8388608);

for bx = xl:xh
    for by = yl:yh
        if ~P_BlockLinesIterator(d, bx, by, @PIT_CheckLine)
            r = false;
            return;
        end
    end
end

r = true;
end

function r = PIT_CheckLine(d, ld)
%PIT_CHECKLINE  Adjusts tmfloorz and tmceilingz as lines are contacted.
E = d.E;
if d.tmbbox(4) <= d.ln_bbox(ld, 3) ...
        || d.tmbbox(3) >= d.ln_bbox(ld, 4) ...
        || d.tmbbox(1) <= d.ln_bbox(ld, 2) ...
        || d.tmbbox(2) >= d.ln_bbox(ld, 1)
    r = true;
    return;
end
if P_BoxOnLineSide(d, d.tmbbox, ld) ~= -1
    r = true;
    return;
end

% A line has been hit.
% The moving thing's destination position will cross the given line.
% If this should not be allowed, return false.
% If the line is special, keep track of it to process later if the move is proven ok.
% NOTE: specials are NOT sorted by order, so two special lines that are only 8 pixels
% apart could be crossed in either order.
if d.ln_backsector(ld) == 0
    r = false;  % one sided line
    return;
end
if bitand(d.mo_flags(d.tmthing), E.MF_MISSILE) == 0
    if bitand(d.ln_flags(ld), E.ML_BLOCKING) ~= 0
        r = false;  % explicitly blocking everything
        return;
    end
    if d.mo_player(d.tmthing) == 0 && bitand(d.ln_flags(ld), E.ML_BLOCKMONSTERS) ~= 0
        r = false;  % block monsters only
        return;
    end
end

% set openrange, opentop, openbottom
P_LineOpening(d, ld);

% adjust floor / ceiling heights
if d.opentop < d.tmceilingz
    d.tmceilingz = d.opentop;
    d.ceilingline = ld;
end
if d.openbottom > d.tmfloorz
    d.tmfloorz = d.openbottom;
end
if d.lowfloor < d.tmdropoffz
    d.tmdropoffz = d.lowfloor;
end

% if contacted a special line, add it to the list
if d.ln_special(ld) ~= 0
    n = d.numspechit + 1;
    d.spechit(n) = ld;
    d.numspechit = n;
end
r = true;
end

function r = PIT_CheckThing(d, thing)
%PIT_CHECKTHING  Checks a thing against the moving tmthing, with what contact causes.
E = d.E;
if bitand(d.mo_flags(thing), bitor(bitor(E.MF_SOLID, E.MF_SPECIAL), E.MF_SHOOTABLE)) == 0
    r = true;
    return;
end
blockdist = wrap32(d.mo_radius(thing) + d.mo_radius(d.tmthing));
if wrap32(abs(wrap32(d.mo_x(thing) - d.tmx))) >= blockdist ...
        || wrap32(abs(wrap32(d.mo_y(thing) - d.tmy))) >= blockdist
    % didn't hit it
    r = true;
    return;
end
% don't clip against self
if thing == d.tmthing
    r = true;
    return;
end

% check for skulls slamming into things
if bitand(d.mo_flags(d.tmthing), E.MF_SKULLFLY) ~= 0
    damage = (rem(P_Random(d), 8) + 1) * d.mi_damage(d.mo_type(d.tmthing) + 1);
    P_DamageMobj(d, thing, d.tmthing, d.tmthing, damage);
    tm = d.tmthing;
    d.mo_flags(tm) = d.mo_flags(tm) - bitand(d.mo_flags(tm), E.MF_SKULLFLY);
    d.mo_momz(tm) = 0;
    d.mo_momy(tm) = 0;
    d.mo_momx(tm) = 0;
    P_SetMobjState(d, tm, d.mi_spawnstate(d.mo_type(tm) + 1));
    r = false;  % stop moving
    return;
end

% missiles can hit other things
if bitand(d.mo_flags(d.tmthing), E.MF_MISSILE) ~= 0
    tm = d.tmthing;
    % see if it went over / under
    if d.mo_z(tm) > wrap32(d.mo_z(thing) + d.mo_height(thing))
        r = true;   % overhead
        return;
    end
    if wrap32(d.mo_z(tm) + d.mo_height(tm)) < d.mo_z(thing)
        r = true;   % underneath
        return;
    end
    target = d.mo_target(tm);
    if target > 0
        ttype = d.mo_type(target);
        thtype = d.mo_type(thing);
        if ttype == thtype ...
                || (ttype == E.MT_KNIGHT && thtype == E.MT_BRUISER) ...
                || (ttype == E.MT_BRUISER && thtype == E.MT_KNIGHT)
            % Don't hit same species as originator.
            if thing == target
                r = true;
                return;
            end
            if thtype ~= E.MT_PLAYER
                % Explode, but do no damage.
                % Let players missile other players.
                r = false;
                return;
            end
        end
    end
    if bitand(d.mo_flags(thing), E.MF_SHOOTABLE) == 0
        % didn't do any damage
        r = bitand(d.mo_flags(thing), E.MF_SOLID) == 0;
        return;
    end
    % damage / explode
    damage = (rem(P_Random(d), 8) + 1) * d.mi_damage(d.mo_type(d.tmthing) + 1);
    P_DamageMobj(d, thing, d.tmthing, d.mo_target(d.tmthing), damage);
    % don't traverse any more
    r = false;
    return;
end

% check for special pickup
if bitand(d.mo_flags(thing), E.MF_SPECIAL) ~= 0
    solid = bitand(d.mo_flags(thing), E.MF_SOLID) ~= 0;
    if bitand(d.tmflags, E.MF_PICKUP) ~= 0
        % can remove thing
        P_TouchSpecialThing(d, thing, d.tmthing);
    end
    r = ~solid;
    return;
end

r = bitand(d.mo_flags(thing), E.MF_SOLID) == 0;
end
