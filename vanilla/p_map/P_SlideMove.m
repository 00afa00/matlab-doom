function P_SlideMove(d, mo)
%P_SLIDEMOVE  The momx / momy move is bad, so try to slide along a wall.
%   Find the first line hit, move flush to it, and slide along it.
%   This is a kludgy mess.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
FRACUNIT = 65536;
d.slidemo = mo;
hitcount = 0;

while true      % retry:
    hitcount = hitcount + 1;
    if hitcount == 3
        stairstep(d, mo);   % don't loop forever
        return;
    end

    % trace along the three leading corners
    if d.mo_momx(mo) > 0
        leadx = wrap32(d.mo_x(mo) + d.mo_radius(mo));
        trailx = wrap32(d.mo_x(mo) - d.mo_radius(mo));
    else
        leadx = wrap32(d.mo_x(mo) - d.mo_radius(mo));
        trailx = wrap32(d.mo_x(mo) + d.mo_radius(mo));
    end

    if d.mo_momy(mo) > 0
        leady = wrap32(d.mo_y(mo) + d.mo_radius(mo));
        traily = wrap32(d.mo_y(mo) - d.mo_radius(mo));
    else
        leady = wrap32(d.mo_y(mo) - d.mo_radius(mo));
        traily = wrap32(d.mo_y(mo) + d.mo_radius(mo));
    end

    d.bestslidefrac = FRACUNIT + 1;

    P_PathTraverse(d, leadx, leady, wrap32(leadx + d.mo_momx(mo)), wrap32(leady + d.mo_momy(mo)), ...
        E.PT_ADDLINES, @PTR_SlideTraverse);
    P_PathTraverse(d, trailx, leady, wrap32(trailx + d.mo_momx(mo)), wrap32(leady + d.mo_momy(mo)), ...
        E.PT_ADDLINES, @PTR_SlideTraverse);
    P_PathTraverse(d, leadx, traily, wrap32(leadx + d.mo_momx(mo)), wrap32(traily + d.mo_momy(mo)), ...
        E.PT_ADDLINES, @PTR_SlideTraverse);

    % move up to the wall
    if d.bestslidefrac == FRACUNIT + 1
        % the move most have hit the middle, so stairstep
        stairstep(d, mo);
        return;
    end

    % fudge a bit to make sure it doesn't hit
    d.bestslidefrac = d.bestslidefrac - 2048;
    if d.bestslidefrac > 0
        newx = FixedMul(d.mo_momx(mo), d.bestslidefrac);
        newy = FixedMul(d.mo_momy(mo), d.bestslidefrac);
        if ~P_TryMove(d, mo, wrap32(d.mo_x(mo) + newx), wrap32(d.mo_y(mo) + newy))
            stairstep(d, mo);
            return;
        end
    end

    % Now continue along the wall.
    % First calculate remainder.
    d.bestslidefrac = FRACUNIT - (d.bestslidefrac + 2048);

    if d.bestslidefrac > FRACUNIT
        d.bestslidefrac = FRACUNIT;
    end

    if d.bestslidefrac <= 0
        return;
    end

    d.tmxmove = FixedMul(d.mo_momx(mo), d.bestslidefrac);
    d.tmymove = FixedMul(d.mo_momy(mo), d.bestslidefrac);

    P_HitSlideLine(d, d.bestslideline);     % clip the moves

    d.mo_momx(mo) = d.tmxmove;
    d.mo_momy(mo) = d.tmymove;

    if P_TryMove(d, mo, wrap32(d.mo_x(mo) + d.tmxmove), wrap32(d.mo_y(mo) + d.tmymove))
        return;
    end
    % goto retry
end
end

function stairstep(d, mo)
%STAIRSTEP  The stairstep label of P_SlideMove.
if ~P_TryMove(d, mo, d.mo_x(mo), wrap32(d.mo_y(mo) + d.mo_momy(mo)))
    P_TryMove(d, mo, wrap32(d.mo_x(mo) + d.mo_momx(mo)), d.mo_y(mo));
end
end

function P_HitSlideLine(d, ld)
%P_HITSLIDELINE  Adjusts the xmove / ymove so that the next move will slide along the wall.
E = d.E;
if d.ln_slopetype(ld) == E.ST_HORIZONTAL
    d.tmymove = 0;
    return;
end
if d.ln_slopetype(ld) == E.ST_VERTICAL
    d.tmxmove = 0;
    return;
end

side = P_PointOnLineSide(d, d.mo_x(d.slidemo), d.mo_y(d.slidemo), ld);

lineangle = R_PointToAngle2(d, 0, 0, d.ln_dx(ld), d.ln_dy(ld));

if side == 1
    lineangle = mod(lineangle + E.ANG180, 4294967296);
end

moveangle = R_PointToAngle2(d, 0, 0, d.tmxmove, d.tmymove);
deltaangle = mod(moveangle - lineangle, 4294967296);

if deltaangle > E.ANG180
    deltaangle = mod(deltaangle + E.ANG180, 4294967296);
end

lineangle = floor(lineangle / 524288);
deltaangle = floor(deltaangle / 524288);

movelen = P_AproxDistance(d.tmxmove, d.tmymove);
newlen = FixedMul(movelen, d.finecosine(deltaangle + 1));

d.tmxmove = FixedMul(newlen, d.finecosine(lineangle + 1));
d.tmymove = FixedMul(newlen, d.finesine(lineangle + 1));
end

function r = PTR_SlideTraverse(d, k)
%PTR_SLIDETRAVERSE  Finds the closest line blocking the slide.
if ~d.ic_isaline(k)
    error('doom:PTR_SlideTraverse', 'PTR_SlideTraverse: not a line?');
end
li = d.ic_d(k);
mo = d.slidemo;

if bitand(d.ln_flags(li), d.E.ML_TWOSIDED) == 0
    if P_PointOnLineSide(d, d.mo_x(mo), d.mo_y(mo), li) ~= 0
        % don't hit the back side
        r = true;
        return;
    end
else
    % set openrange, opentop, openbottom
    P_LineOpening(d, li);

    if d.openrange >= d.mo_height(mo) ...                   % else doesn't fit
            && wrap32(d.opentop - d.mo_z(mo)) >= d.mo_height(mo) ...    % else mobj is too high
            && wrap32(d.openbottom - d.mo_z(mo)) <= 1572864         % else too big a step up
        % this line doesn't block movement
        r = true;
        return;
    end
end

% the line does block movement, see if it is closer than best so far
if d.ic_frac(k) < d.bestslidefrac
    d.secondslidefrac = d.bestslidefrac;
    d.secondslideline = d.bestslideline;
    d.bestslidefrac = d.ic_frac(k);
    d.bestslideline = li;
end
r = false;  % stop
end
