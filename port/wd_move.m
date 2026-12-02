function p = wd_move(L, p, in, dt)
%WD_MOVE  Advance the player. P has x, y, z, ang; IN has fwd, strafe, turn, run.
%   Walls slide the player, steps up to 24 units are climbed and openings lower
%   than 56 units block, matching Doom's movement limits. Moving sectors can
%   leave the player overlapping a line, so a line only blocks a move that
%   would bring the player closer to it.
%
%   As in Doom, a step is measured from the feet, and the body rests on the highest
%   floor it overlaps. Some levels need this: E3M2 crosses a gap barely wider than
%   the player from one ledge to the next. A fall starts slowly for the same reason.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

RADIUS = 16; EYE = 41; STEP = 24; HEIGHT = 56;
GRAVITY = 1225; FIRST_FALL = 70;              % per tic: 1 more each tic, starting at 2

p.ang = p.ang - in.turn * 2.6 * dt;
spd = 292 + 291 * in.run;                     % Doom's top speeds; E2M6 needs a running jump
old2 = dist2(p.x, p.y);
if in.fwd ~= 0 || in.strafe ~= 0
    fx = cos(p.ang); fy = sin(p.ang);
    vx = in.fwd * fx + in.strafe * fy;
    vy = in.fwd * fy - in.strafe * fx;
    nv = hypot(vx, vy);
    dx = vx / nv * spd * dt;
    dy = vy / nv * spd * dt;
    curFloor = max(restingFloor(p.x, p.y, old2), p.z - EYE);
    if ~blocked(p.x + dx, p.y + dy)
        p.x = p.x + dx; p.y = p.y + dy;
    elseif ~blocked(p.x + dx, p.y)
        p.x = p.x + dx;
    elseif ~blocked(p.x, p.y + dy)
        p.y = p.y + dy;
    end
end

sec = wd_sector(L, p.x, p.y);
target = restingFloor(p.x, p.y, dist2(p.x, p.y)) + EYE;
% A player standing in a sector stays on its floor when that floor moves down.
riding = isfield(p, 'standingIn') && p.standingIn == sec;
if ~isfield(p, 'fallSpeed'), p.fallSpeed = 0; end
if p.z < target
    p.z = min(target, p.z + 300 * dt);        % climb steps and ride lifts
elseif riding
    p.z = target;
else
    p.z = max(target, p.z - p.fallSpeed * dt);    % as in Doom, the first tic drops nothing
    p.fallSpeed = max(FIRST_FALL, p.fallSpeed + GRAVITY * dt);
end
if p.z == target
    p.fallSpeed = 0;
end
% Resting on a ledge beside the sector does not count as standing on its floor.
if p.z == L.secFloor(sec) + EYE
    p.standingIn = sec;
else
    p.standingIn = 0;
end
p.z = min(p.z, L.secCeil(sec) - 4);

    function f = restingFloor(x, y, d2)
        % Doom skips lines the body cannot pass. Floors too high to step on are
        % skipped too, because a moving sector may have just risen next to the player.
        f = L.secFloor(wd_sector(L, x, y));
        touching = d2 < RADIUS^2 & ~L.lnBlock & L.lnMaxFloor - (p.z - EYE) <= STEP;
        if any(touching), f = max(f, max(L.lnMaxFloor(touching))); end
    end

    function d2 = dist2(x, y)
        t = max(0, min(1, ((x - L.lnX1) .* L.lnDX + (y - L.lnY1) .* L.lnDY) ./ L.lnLen2));
        d2 = (L.lnX1 + t .* L.lnDX - x).^2 + (L.lnY1 + t .* L.lnDY - y).^2;
    end

    function tf = blocked(x, y)
        new2 = dist2(x, y);
        hit = new2 < RADIUS^2 & new2 < old2 - 1e-6;
        tf = any(hit) && (any(L.lnBlock(hit)) ...
            || any(L.lnMaxFloor(hit) - curFloor > STEP) ...
            || any(L.lnGap(hit) < HEIGHT));
        if tf, return; end
        % Solid things block unless the player is already moving out of them.
        T = L.things;
        if ~isempty(T.x)
            gap = T.r + RADIUS;
            newHit = T.solid & abs(T.x - x) < gap & abs(T.y - y) < gap;
            if any(newHit)
                oldD = max(abs(T.x(newHit) - p.x), abs(T.y(newHit) - p.y));
                newD = max(abs(T.x(newHit) - x), abs(T.y(newHit) - y));
                if any(newD < oldD)
                    tf = true;
                    return;
                end
            end
        end
        % A long step must never jump across a solid line.
        mx = x - p.x; my = y - p.y;
        ax = L.lnX1 - p.x; ay = L.lnY1 - p.y;
        den = mx * L.lnDY - my * L.lnDX;
        s = (ax .* L.lnDY - ay .* L.lnDX) ./ den;
        u = (ax * my - ay * mx) ./ den;
        tf = any(L.lnBlock & den ~= 0 & s > 0 & s < 1 & u > 0 & u < 1);
    end
end
