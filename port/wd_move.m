function p = wd_move(L, p, in, dt)
%WD_MOVE  Advance the player. P has x, y, z, ang; IN has fwd, strafe, turn, run.
%   Walls slide the player, steps up to 24 units are climbed and openings lower
%   than 56 units block, matching Doom's movement limits. Moving sectors can
%   leave the player overlapping a line, so a line only blocks a move that
%   would bring the player closer to it.
RADIUS = 16; EYE = 41; STEP = 24; HEIGHT = 56;

p.ang = p.ang - in.turn * 2.6 * dt;
spd = 280 + 220 * in.run;
if in.fwd ~= 0 || in.strafe ~= 0
    fx = cos(p.ang); fy = sin(p.ang);
    vx = in.fwd * fx + in.strafe * fy;
    vy = in.fwd * fy - in.strafe * fx;
    nv = hypot(vx, vy);
    dx = vx / nv * spd * dt;
    dy = vy / nv * spd * dt;
    curFloor = L.secFloor(wd_sector(L, p.x, p.y));
    old2 = dist2(p.x, p.y);
    if ~blocked(p.x + dx, p.y + dy)
        p.x = p.x + dx; p.y = p.y + dy;
    elseif ~blocked(p.x + dx, p.y)
        p.x = p.x + dx;
    elseif ~blocked(p.x, p.y + dy)
        p.y = p.y + dy;
    end
end

sec = wd_sector(L, p.x, p.y);
target = L.secFloor(sec) + EYE;
if p.z < target
    p.z = min(target, p.z + 300 * dt);        % climb steps and ride lifts
else
    p.z = max(target, p.z - 300 * dt);        % fall
end
p.z = min(p.z, L.secCeil(sec) - 4);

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
