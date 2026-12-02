function [L, W, p] = wd_combat(L, W, p, cmd, arg)
%WD_COMBAT  Weapons, pickups, projectiles, monsters and damage.
%   The file has five parts, in this order: player and weapons, pickups,
%   projectiles, sight and sound, monsters.
%   p = player state; [~, ~, p] = wd_combat(L, W, p, 'init') fills in the fields.
%   [L, W, p] = wd_combat(L, W, p, 'tick', arg) runs arg.tics game tics at 35 Hz.
%   arg has fields tics, fire, slot (0 or 1..7), moving.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

I = L.info;
T = L.things;
M = L.missiles;
TWO_PI = 2 * pi;
PLAYER_R = 16; PLAYER_H = 56; EYE = 41; SHOOT_Z = 36;
teleporters = [];       % lines monsters can teleport through, refreshed every tic

switch cmd
    case 'init'
        initPlayer();
    case 'tick'
        for tick = 1:arg.tics
            playerWeapon();
            pickups();
            tickMissiles();
            tickMonsters();
            hazards();
            countdowns();
        end
    otherwise
        error('wd_combat:cmd', 'Unknown command %s.', cmd);
end
L.things = T;
L.missiles = M;

%% ======================== player ========================
    function initPlayer()
        p.hp = 100; p.armor = 0; p.armorClass = 0;
        p.ammo = [50 0 0 0]; p.maxAmmo = [200 50 50 300];
        p.owned = logical([1 0 1 0 0 0 0 0]);
        p.w = 3; p.pending = 0;
        p.wState = 1;                     % 1 ready, 2 firing, 3 lowering, 4 raising
        p.wIdx = 0; p.wTic = 0; p.wFrame = I.weap(3).ready(1);
        p.sy = 32; p.refire = false;
        p.flashIdx = 0; p.flashTic = 0;
        p.bobPhase = 0; p.bobAmt = 0;
        p.dead = false; p.damage = 0; p.bonus = 0; p.invuln = 0; p.berserk = false;
        p.kills = 0; p.items = 0; p.secrets = 0; p.bag = false; p.noiseCool = 0;
        p.readyTic = 0; p.suit = 0; p.floorTimer = 0;
    end

    function hazards()
        % Crushers and floors that hurt. Only someone standing on the floor is hit.
        if W.crushDamage > 0
            hurtPlayer(W.crushDamage);
            W.crushDamage = 0;
        end
        here = wd_sector(L, p.x, p.y);
        if L.secSpecial(here) == I.secretSpecial && p.z - EYE <= L.secFloor(here) + 1 && ~p.dead
            p.secrets = p.secrets + 1;
            L.secSpecial(here) = 0;
        end
        p.floorTimer = p.floorTimer + 1;
        if p.floorTimer < 32, return; end
        p.floorTimer = 0;
        sec = wd_sector(L, p.x, p.y);
        rule = find(I.hurtFloors(:, 1) == L.secSpecial(sec), 1);
        onFloor = p.z - EYE <= L.secFloor(sec) + 1;
        if isempty(rule) || ~onFloor || p.dead, return; end
        endsLevel = L.secSpecial(sec) == I.exitWhenLow;
        if p.suit == 0 || endsLevel             % the suit does not help on this one
            hurtPlayer(I.hurtFloors(rule, 2));
        end
        if endsLevel && p.hp <= 10
            W.exit = 1;
        end
    end

    function countdowns()
        p.damage = max(0, p.damage - 1);
        p.bonus = max(0, p.bonus - 1);
        p.invuln = max(0, p.invuln - 1);
        p.suit = max(0, p.suit - 1);
        p.noiseCool = max(0, p.noiseCool - 1);
        if arg.moving && ~p.dead
            p.bobAmt = min(8, p.bobAmt + 1);
        else
            p.bobAmt = max(0, p.bobAmt - 1);
        end
        p.bobPhase = p.bobPhase + 0.18;
    end

    function sfx(name, x, y)
        % NAME may be a list to choose from. No random numbers: a sound must not change
        % how the game plays, and the tests rely on their random sequence.
        if isempty(name), return; end
        if nargin < 2, x = []; y = []; end
        if iscell(name), name = name{mod(frameCount(), numel(name)) + 1}; end
        if size(W.sfx, 1) < 32, W.sfx(end + 1, :) = {name, x, y}; end
    end

    function n = frameCount()
        n = sum(T.tic(:) > 0) + numel(M.x);
    end

    function msg(text)
        W.msg = text;
        W.msgT = 2.5;
    end

    function playerWeapon()
        wp = I.weap(p.w);
        if p.dead
            p.sy = min(128, p.sy + 6);
            return;
        end
        if p.flashTic > 0
            p.flashTic = p.flashTic - 1;
            if p.flashTic == 0 && p.flashIdx > 0
                p.flashIdx = p.flashIdx + 1;
                if p.flashIdx <= numel(wp.flashF)
                    p.flashTic = wp.flashT(p.flashIdx);
                else
                    p.flashIdx = 0;
                end
            end
        end
        switch p.wState
            case 1
                p.readyTic = p.readyTic + 1;
                if numel(wp.ready) > 1
                    p.wFrame = wp.ready(1 + mod(floor(p.readyTic / 4), numel(wp.ready)));
                else
                    p.wFrame = wp.ready(1);
                end
                if arg.slot > 0
                    chooseSlot(arg.slot);
                end
                if p.wState == 1 && arg.fire
                    if hasAmmo(p.w)
                        startFire(wp);
                    else
                        autoSwitch();
                    end
                end
                if p.wState == 1, p.refire = false; end
            case 2
                p.wTic = p.wTic - 1;
                while p.wTic <= 0
                    p.wIdx = p.wIdx + 1;
                    if p.wIdx > numel(wp.fire)
                        p.wState = 1; p.wFrame = wp.ready(1);
                        if arg.fire && hasAmmo(p.w)
                            p.refire = true;
                            startFire(wp);
                        end
                        break;
                    end
                    p.wFrame = wp.fire(p.wIdx);
                    p.wTic = wp.tics(p.wIdx);
                    if any(p.wIdx == wp.shotAt)
                        shoot();
                    end
                end
            case 3
                p.sy = p.sy + 6;
                if p.sy >= 128
                    p.w = p.pending; p.pending = 0;
                    p.wState = 4; p.wFrame = I.weap(p.w).ready(1);
                end
            case 4
                p.sy = p.sy - 6;
                if p.sy <= 32
                    p.sy = 32; p.wState = 1;
                end
        end
    end

    function startFire(wp)
        p.wState = 2; p.wIdx = 1;
        p.wFrame = wp.fire(1);
        p.wTic = wp.tics(1);
        if any(1 == wp.shotAt), shoot(); end
    end

    function tf = hasAmmo(w)
        wp = I.weap(w);
        tf = wp.ammo == 0 || p.ammo(wp.ammo) >= wp.per;
    end

    function chooseSlot(slot)
        options = I.slotOrder{slot};
        options = options(p.owned(options));
        if isempty(options), return; end
        k = find(options == p.w, 1);
        if isempty(k)
            target = options(1);
        else
            target = options(mod(k, numel(options)) + 1);
        end
        if target ~= p.w && hasAmmo(target)
            p.pending = target; p.wState = 3; p.flashIdx = 0; p.flashTic = 0;
        end
    end

    function autoSwitch()
        for w = [7 5 4 3 6 8 2 1]
            if p.owned(w) && hasAmmo(w)
                if w ~= p.w
                    p.pending = w; p.wState = 3;
                end
                return;
            end
        end
    end

    function shoot()
        wp = I.weap(p.w);
        if wp.ammo > 0
            p.ammo(wp.ammo) = p.ammo(wp.ammo) - wp.per;
        end
        sfx(I.weapSfx{p.w});
        if ~isempty(wp.flashF)
            p.flashIdx = 1;
            p.flashTic = wp.flashT(1);
        end
        z = p.z - EYE + SHOOT_Z;
        if p.noiseCool == 0
            noiseAlert();
            p.noiseCool = 10;
        end
        switch p.w
            case 1                                   % fist
                dmg = (1 + floor(rand * 10)) * 2;
                if p.berserk, dmg = dmg * 10; end
                a = p.ang + (rand - rand) * 0.098;
                fireRay(p.x, p.y, z, a, aimSlope(z, 64), 64, dmg, 0);
            case 2                                   % chainsaw
                dmg = (1 + floor(rand * 10)) * 2;
                a = p.ang + (rand - rand) * 0.098;
                fireRay(p.x, p.y, z, a, aimSlope(z, 65), 65, dmg, 0);
            case {3, 5}                              % pistol, chaingun
                a = p.ang;
                if p.refire, a = a + (rand - rand) * 0.098; end
                fireRay(p.x, p.y, z, a, aimSlope(z, 1024), 2048, (1 + floor(rand * 3)) * 5, 0);
            case 4                                   % shotgun
                s = aimSlope(z, 1024);
                for k = 1:7
                    fireRay(p.x, p.y, z, p.ang + (rand - rand) * 0.098, s, 2048, ...
                        (1 + floor(rand * 3)) * 5, 0);
                end
            case 6
                spawnMissile(I.ROCKET, p.x, p.y, z, p.ang, aimSlope(z, 1024), 0, wd_sector(L, p.x, p.y));
            case 7
                spawnMissile(I.PLASMA, p.x, p.y, z, p.ang, aimSlope(z, 1024), 0, wd_sector(L, p.x, p.y));
            case 8
                spawnMissile(I.BFG, p.x, p.y, z, p.ang, aimSlope(z, 1024), 0, wd_sector(L, p.x, p.y));
        end
    end

    function slope = aimSlope(z, range)
        % Doom has no vertical aiming: the game finds a target on the bullet's
        % line, or just to either side of it, and tilts the shot towards it.
        slope = 0;
        for delta = [0 0.0982 -0.0982]
            a = p.ang + delta;
            ca = cos(a); sa = sin(a);
            dx = T.x - p.x; dy = T.y - p.y;
            along = dx * ca + dy * sa;
            perp = abs(dx * sa - dy * ca);
            cand = find(T.mon > 0 & T.hp > 0 & along > 0 & along <= range & perp <= T.r);
            if isempty(cand), continue; end
            [~, o] = sort(along(cand));
            bz = baseZ();
            for c = cand(o)'
                s = (bz(c) + T.h(c) / 2 - z) / along(c);
                if traceWalls(p.x, p.y, z, ca, sa, s, along(c)) >= 1
                    slope = s;
                    return;
                end
            end
        end
    end

    function bz = baseZ()
        bz = L.secFloor(T.sec);
        fly = ~isnan(T.z);
        bz(fly) = T.z(fly);
    end

    function [t, ln] = traceWalls(x, y, z, ca, sa, slope, range)
        % Fraction of RANGE travelled before a wall stops the shot (inf if none).
        ddx = ca * range; ddy = sa * range;
        den = ddx * L.lnDY - ddy * L.lnDX;
        ax = L.lnX1 - x; ay = L.lnY1 - y;
        s = (ax .* L.lnDY - ay .* L.lnDX) ./ den;
        u = (ax * ddy - ay * ddx) ./ den;
        idx = find(den ~= 0 & s > 0 & s < 1 & u >= 0 & u <= 1);
        t = inf; ln = 0;
        if isempty(idx), return; end
        ss = s(idx);
        zAt = z + slope * range * ss;
        solid = L.lnSecB(idx) == 0 | zAt < L.lnMaxFloor(idx) | zAt > L.lnMaxFloor(idx) + L.lnGap(idx);
        if any(solid)
            cand = idx(solid);
            [t, pick] = min(ss(solid));
            ln = cand(pick);
        end
    end

    function fireRay(x, y, z, a, slope, range, dmg, shooterUid)
        ca = cos(a); sa = sin(a);
        [t, ln] = traceWalls(x, y, z, ca, sa, slope, range);
        wallD = min(t, 1) * range;
        dx = T.x - x; dy = T.y - y;
        along = dx * ca + dy * sa;
        perp = abs(dx * sa - dy * ca);
        bz = baseZ();
        zAt = z + slope * along;
        hit = find(T.mon > 0 & T.hp > 0 & T.uid ~= shooterUid & along > 0 & along < wallD ...
            & perp <= T.r & zAt >= bz & zAt <= bz + T.h);
        best = 0; bestD = inf;
        if ~isempty(hit)
            [bestD, q] = min(along(hit));
            best = hit(q);
        end
        if shooterUid ~= 0 && ~p.dead
            pdx = p.x - x; pdy = p.y - y;
            pa = pdx * ca + pdy * sa;
            pz0 = p.z - EYE;
            zp = z + slope * pa;
            if pa > 0 && pa < wallD && pa < bestD && abs(pdx * sa - pdy * ca) <= PLAYER_R ...
                    && zp >= pz0 && zp <= pz0 + PLAYER_H
                hurtPlayer(dmg);
                return;
            end
        end
        if best > 0
            bloodZ = z + slope * bestD;
            spawnEffect(I.BLOOD, x + ca * (bestD - 4), y + sa * (bestD - 4), bloodZ, T.sec(best));
            hurtThing(best, dmg, shooterUid);
        elseif t <= 1
            d = t * range - 4;
            px2 = x + ca * d; py2 = y + sa * d;
            spawnEffect(I.PUFF, px2, py2, z + slope * d, wd_sector(L, px2, py2));
            if shooterUid == 0 && ln > 0
                [L, W] = wd_specials('shoot', L, W, [], ln);
            end
        end
    end

    function hurtPlayer(dmg)
        if p.dead || p.invuln > 0, return; end
        if L.skill == 1, dmg = floor(dmg / 2); end
        if p.armorClass > 0
            if p.armorClass == 1, saved = floor(dmg / 3); else, saved = floor(dmg / 2); end
            saved = min(saved, p.armor);
            p.armor = p.armor - saved;
            if p.armor == 0, p.armorClass = 0; end
            dmg = dmg - saved;
        end
        p.hp = p.hp - dmg;
        p.damage = min(100, p.damage + dmg);
        if p.hp <= 0
            p.hp = 0;
            p.dead = true;
            sfx('DSPLDETH');
        else
            sfx('DSPLPAIN');
        end
    end

%% ======================== pickups ========================
    function pickups()
        if p.dead || isempty(T.x), return; end
        near = find(T.item > 0 & abs(T.x - p.x) < 20 + PLAYER_R & abs(T.y - p.y) < 20 + PLAYER_R);
        if isempty(near), return; end
        taken = false(numel(T.x), 1);
        feet = p.z - EYE;
        for i = near'
            z = L.secFloor(T.sec(i));
            if z - feet > PLAYER_H || z - feet < -8, continue; end
            if tryPickup(T.item(i)), taken(i) = true; end
        end
        if any(taken), removeThings(taken); end
    end

    function ok = tryPickup(q)
        d = I.itemData(q, :);
        kind = d(1); a = d(2); b = d(3);
        ok = true;
        ammoScale = 1 + any(L.skill == [1 5]);
        switch kind
            case 1
                if p.ammo(a) >= p.maxAmmo(a), ok = false; return; end
                p.ammo(a) = min(p.maxAmmo(a), p.ammo(a) + b * ammoScale);
            case 2
                wp = I.weap(a);
                has = p.owned(a);
                full = wp.ammo == 0 || p.ammo(wp.ammo) >= p.maxAmmo(wp.ammo);
                if has && full, ok = false; return; end
                if wp.ammo > 0
                    p.ammo(wp.ammo) = min(p.maxAmmo(wp.ammo), p.ammo(wp.ammo) + b * ammoScale);
                end
                if ~has
                    p.owned(a) = true;
                    p.pending = a;
                    if p.wState == 1, p.wState = 3; end
                end
            case 3
                if p.hp >= b, ok = false; return; end
                p.hp = min(b, p.hp + a);
            case 4
                if p.armor >= b, ok = false; return; end
                p.armor = b; p.armorClass = a;
            case 5
                p.armor = min(200, p.armor + 1);
                if p.armorClass == 0, p.armorClass = 1; end
            case 6
                p.hp = min(200, p.hp + 100);
            case 7
                p.hp = 200; p.armor = 200; p.armorClass = 2;
            case 8
                if ~p.bag
                    p.maxAmmo = p.maxAmmo * 2;
                    p.bag = true;
                end
                p.ammo = min(p.maxAmmo, p.ammo + [10 4 1 20] * ammoScale);
            case 9
                p.invuln = 30 * 35;
            case 10
                p.berserk = true;
                p.hp = max(p.hp, 100);
            case 12
                W.keys(a) = true;
            case 13
                p.suit = 60 * 35;
            case 14
                W.allMap = true;
        end
        if any(I.countItemTypes == I.itemTypes(q)), p.items = p.items + 1; end
        p.bonus = min(36, p.bonus + 6);
        msg(I.itemMsg{q});
        if kind == 2
            sfx('DSWPNUP');
        elseif any(kind == [6 7 9 10 13 14])
            sfx('DSGETPOW');
        else
            sfx('DSITEMUP');
        end
    end

    function removeThings(mask)
        fn = fieldnames(T);
        for f = 1:numel(fn)
            T.(fn{f})(mask) = [];
        end
    end

%% ======================== projectiles ========================
    function spawnMissile(kind, x, y, z, a, slope, owner, sec)
        pj = I.proj(kind);
        speed = pj.speed;
        if L.skill == 5 && any(kind == [1 2 3]), speed = 20; end
        ca = cos(a); sa = sin(a);
        n = numel(M.x) + 1;
        M.x(n, 1) = x + ca * 16; M.y(n, 1) = y + sa * 16; M.z(n, 1) = z;
        M.vx(n, 1) = ca * speed; M.vy(n, 1) = sa * speed; M.vz(n, 1) = slope * speed;
        M.ang(n, 1) = a; M.owner(n, 1) = owner; M.kind(n, 1) = kind;
        M.spr(n, 1) = L.sprId(pj.spr); M.fr(n, 1) = pj.fly(1) - 'A' + 1;
        M.st(n, 1) = 1; M.tic(n, 1) = 4; M.idx(n, 1) = 1; M.sec(n, 1) = sec;
    end

    function spawnEffect(kind, x, y, z, sec)
        pj = I.proj(kind);
        n = numel(M.x) + 1;
        M.x(n, 1) = x; M.y(n, 1) = y; M.z(n, 1) = z;
        M.vx(n, 1) = 0; M.vy(n, 1) = 0; M.vz(n, 1) = 0;
        M.ang(n, 1) = 0; M.owner(n, 1) = 0; M.kind(n, 1) = kind;
        M.spr(n, 1) = L.sprId(pj.boomSpr); M.fr(n, 1) = pj.boom(1) - 'A' + 1;
        M.st(n, 1) = 2; M.tic(n, 1) = pj.boomTics; M.idx(n, 1) = 1; M.sec(n, 1) = sec;
    end

    function tickMissiles()
        n = numel(M.x);
        if n == 0, return; end
        kill = false(n, 1);
        for i = 1:n
            pj = I.proj(M.kind(i));
            if M.st(i) == 2
                M.tic(i) = M.tic(i) - 1;
                if M.tic(i) <= 0
                    M.idx(i) = M.idx(i) + 1;
                    if M.idx(i) > numel(pj.boom)
                        kill(i) = true;
                    else
                        M.fr(i) = pj.boom(M.idx(i)) - 'A' + 1;
                        M.tic(i) = pj.boomTics;
                    end
                end
                continue;
            end
            M.tic(i) = M.tic(i) - 1;
            if M.tic(i) <= 0
                M.tic(i) = 4;
                M.idx(i) = mod(M.idx(i), numel(pj.fly)) + 1;
                M.fr(i) = pj.fly(M.idx(i)) - 'A' + 1;
            end
            flyMissile(i, pj);
        end
        % Effects appended during this tick lie beyond the original n.
        keep = true(numel(M.x), 1);
        keep(1:n) = ~kill;
        if ~all(keep)
            fn = fieldnames(M);
            for f = 1:numel(fn)
                M.(fn{f}) = M.(fn{f})(keep);
            end
        end
    end

    function flyMissile(i, pj)
        x0 = M.x(i); y0 = M.y(i); z0 = M.z(i);
        nx = x0 + M.vx(i); ny = y0 + M.vy(i); nz = z0 + M.vz(i);

        % Things first: direct hits count before walls on the same step.
        tR = T.r + pj.r;
        bz = baseZ();
        cand = find(T.mon > 0 & T.hp > 0 & T.uid ~= M.owner(i) & abs(T.x - nx) < tR & abs(T.y - ny) < tR ...
            & nz + pj.h >= bz & nz <= bz + T.h);
        if M.owner(i) ~= 0
            ownerRow = find(T.uid == M.owner(i), 1);
            if ~isempty(ownerRow)
                cand = cand(T.type(cand) ~= T.type(ownerRow));
            end
        end
        if ~isempty(cand)
            target = cand(1);
            explode(i, pj, nx, ny, nz);
            hurtThing(target, (1 + floor(rand * 8)) * pj.dmg, M.owner(i));
            finishExplosion(i, pj, nx, ny, nz);
            return;
        end
        if M.owner(i) ~= 0 && ~p.dead
            feet = p.z - EYE;
            if abs(p.x - nx) < PLAYER_R + pj.r && abs(p.y - ny) < PLAYER_R + pj.r ...
                    && nz + pj.h >= feet && nz <= feet + PLAYER_H
                explode(i, pj, nx, ny, nz);
                hurtPlayer((1 + floor(rand * 8)) * pj.dmg);
                finishExplosion(i, pj, nx, ny, nz);
                return;
            end
        end

        % Walls, then the floor and ceiling.
        ddx = M.vx(i); ddy = M.vy(i);
        den = ddx * L.lnDY - ddy * L.lnDX;
        ax = L.lnX1 - x0; ay = L.lnY1 - y0;
        s = (ax .* L.lnDY - ay .* L.lnDX) ./ den;
        u = (ax * ddy - ay * ddx) ./ den;
        idx = find(den ~= 0 & s > 0 & s <= 1 & u >= 0 & u <= 1);
        if ~isempty(idx)
            zAt = z0 + M.vz(i) * s(idx);
            top = L.lnMaxFloor(idx) + L.lnGap(idx);
            solid = L.lnSecB(idx) == 0 | zAt < L.lnMaxFloor(idx) | zAt + pj.h > top;
            if any(solid)
                sAll = s(idx);
                st = min(sAll(solid));
                hx = x0 + ddx * st - sign(ddx) * 2;
                hy = y0 + ddy * st - sign(ddy) * 2;
                explode(i, pj, hx, hy, z0 + M.vz(i) * st);
                finishExplosion(i, pj, hx, hy, z0 + M.vz(i) * st);
                return;
            end
        end
        sec = wd_sector(L, nx, ny);
        if nz < L.secFloor(sec) || nz + pj.h > L.secCeil(sec)
            explode(i, pj, nx, ny, max(L.secFloor(sec), min(nz, L.secCeil(sec) - pj.h)));
            finishExplosion(i, pj, nx, ny, M.z(i));
            return;
        end
        M.x(i) = nx; M.y(i) = ny; M.z(i) = nz; M.sec(i) = sec;
    end

    function explode(i, pj, x, y, z)
        sfx(I.boomSfx{M.kind(i)}, x, y);
        M.x(i) = x; M.y(i) = y; M.z(i) = z;
        M.vx(i) = 0; M.vy(i) = 0; M.vz(i) = 0;
        M.st(i) = 2; M.idx(i) = 1; M.tic(i) = pj.boomTics;
        M.spr(i) = L.sprId(pj.boomSpr);
        M.fr(i) = pj.boom(1) - 'A' + 1;
        M.sec(i) = wd_sector(L, x, y);
    end

    function finishExplosion(i, pj, x, y, z)
        if pj.splash > 0
            radiusDamage(x, y, z, pj.splash, M.owner(i));
        end
        if M.kind(i) == I.BFG && M.owner(i) == 0
            % Tracers spray from the player when the ball lands.
            for k = 1:40
                a = p.ang - pi / 4 + (k - 1) * (pi / 2) / 40;
                dmg = sum(1 + floor(rand(15, 1) * 8));
                z0 = p.z - EYE + SHOOT_Z;
                fireRay(p.x, p.y, z0, a, 0, 1024, dmg, 0);
            end
        end
    end

    function radiusDamage(x, y, z, amount, source)
        hits = find(T.mon > 0 & T.hp > 0);
        for i = hits'
            if any(I.immuneToSplash == T.type(i)), continue; end
            d = max(abs(T.x(i) - x), abs(T.y(i) - y)) - T.r(i);
            d = max(d, 0);
            if d >= amount, continue; end
            bz = L.secFloor(T.sec(i));
            if ~isnan(T.z(i)), bz = T.z(i); end
            if sightTo(wd_sector(L, x, y), x, y, z, T.sec(i), T.x(i), T.y(i), bz, bz + T.h(i))
                hurtThing(i, floor(amount - d), source);
            end
        end
        if ~p.dead
            d = max(abs(p.x - x), abs(p.y - y)) - PLAYER_R;
            d = max(d, 0);
            feet = p.z - EYE;
            if d < amount && sightTo(wd_sector(L, x, y), x, y, z, wd_sector(L, p.x, p.y), p.x, p.y, feet, feet + PLAYER_H)
                hurtPlayer(floor(amount - d));
            end
        end
    end

%% ======================== sight and sound ========================
    function ok = sightTo(s1, x1, y1, z1, s2, x2, y2, zBot, zTop)
        ok = false;
        if L.reject(s1, s2), return; end
        ddx = x2 - x1; ddy = y2 - y1;
        den = ddx * L.lnDY - ddy * L.lnDX;
        ax = L.lnX1 - x1; ay = L.lnY1 - y1;
        s = (ax .* L.lnDY - ay .* L.lnDX) ./ den;
        u = (ax * ddy - ay * ddx) ./ den;
        idx = find(den ~= 0 & s > 0 & s < 1 & u >= 0 & u <= 1);
        topS = zTop - z1;
        botS = zBot - z1;
        if ~isempty(idx)
            if any(L.lnSecB(idx) == 0), return; end
            ss = s(idx);
            bf = L.lnMaxFloor(idx);
            ceilZ = bf + L.lnGap(idx);
            if any(L.lnGap(idx) <= 0), return; end
            topS = min([topS; (ceilZ - z1) ./ ss]);
            botS = max([botS; (bf - z1) ./ ss]);
        end
        ok = topS > botS;
    end

    function noiseAlert()
        % Gunfire spreads through open connections; sound-blocking lines stop it
        % on the second crossing.
        n = L.nSectors;
        level = inf(n, 1);
        start = wd_sector(L, p.x, p.y);
        level(start) = 0;
        queue = start;
        a = L.lnSecA; b = L.lnSecB; open = L.lnGap > 0;
        while ~isempty(queue)
            c = queue(1); queue(1) = [];
            lns = find(open & (a == c | b == c));
            for k = lns'
                other = a(k) + b(k) - c;
                if other == 0, continue; end
                nextLevel = level(c) + L.lnSoundBlock(k);
                if nextLevel >= 2 || nextLevel >= level(other), continue; end
                level(other) = nextLevel;
                queue(end + 1) = other; %#ok<AGROW>
            end
        end
        heard = isfinite(level);
        sleepers = T.mon > 0 & T.st == 1;
        T.heard(sleepers) = heard(T.sec(sleepers));
    end

%% ======================== monsters ========================
    function tickMonsters()
        if isempty(T.x), return; end
        teleporters = find(I.isTeleport(L.lnSpecial + 1));
        active = T.mon > 0 & T.st > 0 & T.st ~= 7;
        T.tic(active) = T.tic(active) - 1;
        due = find(active & T.tic <= 0)';
        for i = due
            think(i);
        end
        if any(T.gone), removeThings(T.gone); end
        if L.skill == 5, respawnCorpses(); end
    end

    function respawnCorpses()
        % On the hardest skill the dead get up again after 12 seconds or so, where they
        % first stood. Barrels and lost souls do not.
        dead = find(T.mon > 0 & T.st == 7 & T.type ~= I.barrelType & T.type ~= I.lostSoulType);
        if isempty(dead), return; end
        T.moveCount(dead) = T.moveCount(dead) + 1;
        for i = dead(T.moveCount(dead) >= 12 * 35)'
            if rand * 8192 >= 5, continue; end
            info = I.mon(T.mon(i));
            corpseSec = T.sec(i);
            T.sec(i) = wd_sector(L, T.spawnX(i), T.spawnY(i));
            if ~canStand(i, info, T.spawnX(i), T.spawnY(i))
                T.sec(i) = corpseSec;
                continue;
            end
            T.x(i) = T.spawnX(i); T.y(i) = T.spawnY(i);
            if ~isnan(T.z(i)), T.z(i) = L.secFloor(T.sec(i)); end
            T.hp(i) = info.hp; T.solid(i) = true; T.st(i) = 1; T.tic(i) = 10; T.idx(i) = 1;
            T.fr(i) = info.idle(1) - 'A' + 1;
            T.moveCount(i) = 0; T.target(i) = 0; T.threshold(i) = 0; T.heard(i) = false;
            sfx('DSTELEPT', T.x(i), T.y(i));
        end
    end

    function think(i)
        info = I.mon(T.mon(i));
        switch T.st(i)
            case 1                                        % asleep, looking around
                T.tic(i) = 10;
                T.idx(i) = mod(T.idx(i), numel(info.idle)) + 1;
                T.fr(i) = info.idle(T.idx(i)) - 'A' + 1;
                if lookForPlayer(i, info)
                    T.st(i) = 2; T.idx(i) = 1; T.tic(i) = 1;
                    T.reaction(i) = 8 * (L.skill ~= 5);     % no delay on the hardest skill
                    sfx(info.sndSee, T.x(i), T.y(i));
                end
            case 2                                        % chasing
                chase(i, info);
            case 3                                        % melee animation
                stepAttack(i, info, info.melee, info.meleeAt, true);
            case 4                                        % ranged animation
                stepAttack(i, info, info.missile, info.missileAt, false);
            case 5                                        % pain
                T.st(i) = 2; T.tic(i) = 1;
            case 6                                        % dying
                T.idx(i) = T.idx(i) + 1;
                isBarrel = T.type(i) == I.barrelType;
                if T.idx(i) <= numel(info.death)
                    T.fr(i) = info.death(T.idx(i)) - 'A' + 1;
                    T.tic(i) = 5;
                    if isBarrel && T.idx(i) == numel(info.death) - 1
                        radiusDamage(T.x(i), T.y(i), L.secFloor(T.sec(i)) + 20, 128, T.target(i));
                    end
                elseif isBarrel
                    T.gone(i) = true;
                    T.st(i) = 7; T.tic(i) = inf;
                else
                    T.st(i) = 7; T.tic(i) = inf;         % corpse stays on the floor
                end
            case 8                                        % lost soul charging
                skullCharge(i, info);
        end
    end

    function ok = lookForPlayer(i, info)
        ok = false;
        if p.dead, return; end
        if T.heard(i) && ~T.ambush(i)
            ok = true;
            return;
        end
        if seesPlayer(i, info, true), ok = true; end
    end

    function ok = seesPlayer(i, info, needFront)
        dx = p.x - T.x(i); dy = p.y - T.y(i);
        d = hypot(dx, dy);
        if needFront && d > 64
            diff = abs(mod(atan2(dy, dx) - T.ang(i) + pi, TWO_PI) - pi);
            if diff > pi / 2
                ok = false;
                return;
            end
        end
        bz = L.secFloor(T.sec(i));
        if ~isnan(T.z(i)), bz = T.z(i); end
        feet = p.z - EYE;
        ok = sightTo(T.sec(i), T.x(i), T.y(i), bz + info.h * 0.75, wd_sector(L, p.x, p.y), p.x, p.y, feet, feet + PLAYER_H);
    end

    function r = targetRow(i)
        % The monster this one is fighting, or 0 for the player. An enemy that has died
        % is forgotten here.
        r = 0;
        if T.target(i) == 0, return; end
        found = find(T.uid == T.target(i), 1);
        if isempty(found) || T.hp(found) <= 0
            T.target(i) = 0;
            T.threshold(i) = 0;
        else
            r = found;
        end
    end

    function [x, y, feet, h, radius, sec] = targetSpot(r)
        if r == 0
            x = p.x; y = p.y; feet = p.z - EYE; h = PLAYER_H; radius = PLAYER_R;
            sec = wd_sector(L, p.x, p.y);
        else
            x = T.x(r); y = T.y(r); h = T.h(r); radius = T.r(r); sec = T.sec(r);
            feet = L.secFloor(sec);
            if ~isnan(T.z(r)), feet = T.z(r); end
        end
    end

    function ok = seesTarget(i, info, r)
        [x, y, feet, h, ~, sec] = targetSpot(r);
        bz = L.secFloor(T.sec(i));
        if ~isnan(T.z(i)), bz = T.z(i); end
        ok = sightTo(T.sec(i), T.x(i), T.y(i), bz + info.h * 0.75, sec, x, y, feet, feet + h);
    end

    function chase(i, info)
        T.tic(i) = info.walkTics;
        if L.skill == 5 && strcmp(info.spr, 'SARG'), T.tic(i) = ceil(info.walkTics / 2); end
        T.idx(i) = mod(T.idx(i), numel(info.walk)) + 1;
        T.fr(i) = info.walk(T.idx(i)) - 'A' + 1;
        if T.reaction(i) > 0
            T.reaction(i) = max(0, T.reaction(i) - info.walkTics);
        end

        % A fight lasts until the enemy dies. Then the player is next, if in sight.
        hadEnemy = T.target(i) ~= 0;
        r = targetRow(i);
        T.threshold(i) = max(0, T.threshold(i) - 1);
        if r == 0 && (p.dead || (hadEnemy && ~seesPlayer(i, info, false)))
            T.st(i) = 1; T.heard(i) = false; T.tic(i) = 10; T.idx(i) = 1;
            return;
        end

        [tx, ty, feet, ~, radius] = targetSpot(r);
        dx = tx - T.x(i); dy = ty - T.y(i);
        d = hypot(dx, dy);

        % After an attack a monster always moves off before anything else, except on
        % the hardest skill.
        if T.attacked(i)
            T.attacked(i) = false;
            if L.skill ~= 5, newChaseDir(i, info, dx, dy); end
            return;
        end

        if info.fly
            % Flyers rise and sink towards the height of their target.
            step = 4 * info.walkTics;
            if T.z(i) < feet - 8
                T.z(i) = T.z(i) + step;
            elseif T.z(i) > feet + 8
                T.z(i) = T.z(i) - step;
            end
            T.z(i) = max(L.secFloor(T.sec(i)), min(T.z(i), L.secCeil(T.sec(i)) - info.h));
        end

        % Melee beats everything when close.
        if ~isempty(info.melee) && d < 64 + radius && seesTarget(i, info, r)
            T.ang(i) = atan2(dy, dx);
            T.st(i) = 3; T.idx(i) = 0; T.tic(i) = 1;
            return;
        end

        % Ranged attacks only come once the current walking leg has run out.
        if ~isempty(info.missile) && (T.moveCount(i) == 0 || L.skill == 5)
            if missileRange(i, info, d) && seesTarget(i, info, r)
                T.ang(i) = atan2(dy, dx);
                T.st(i) = 4; T.idx(i) = 0; T.tic(i) = 1;
                return;
            end
        end

        T.moveCount(i) = T.moveCount(i) - 1;
        if T.moveCount(i) < 0 || ~stepDir(i, info, T.dir(i))
            newChaseDir(i, info, dx, dy);
        end
    end

    function ok = missileRange(i, info, d)
        if T.justHit(i)
            T.justHit(i) = false;
            ok = true;
            return;
        end
        if T.reaction(i) > 0
            ok = false;
            return;
        end
        range = d - 64;
        if isempty(info.melee), range = range - 128; end
        if T.type(i) == 16, range = range / 2; end     % cyberdemon fires more eagerly
        range = min(200, max(0, range));
        ok = rand * 256 >= range;
    end

    function ok = stepDir(i, info, dir)
        a = dir * pi / 4;
        nx = T.x(i) + cos(a) * info.speed;
        ny = T.y(i) + sin(a) * info.speed;
        ok = canStand(i, info, nx, ny);
        if ok
            [crossed, fromFront] = wd_crossed(L, T.x(i), T.y(i), nx, ny, teleporters);
            T.x(i) = nx; T.y(i) = ny;
            T.ang(i) = a;
            T.dir(i) = dir;
            T.sec(i) = wd_sector(L, nx, ny);
            if ~isempty(crossed) && fromFront(1), monsterTeleport(i, info, crossed(1)); end
        end
    end

    function monsterTeleport(i, info, ln)
        dest = wd_teledest(L, L.lnTag(ln));
        if isempty(dest), return; end
        % An occupied arrival spot refuses the teleport and keeps the line alive.
        gap = T.r + info.r;
        occupied = T.solid & abs(T.x - dest(1)) < gap & abs(T.y - dest(2)) < gap;
        occupied(i) = false;
        playerThere = abs(p.x - dest(1)) < PLAYER_R + info.r && abs(p.y - dest(2)) < PLAYER_R + info.r;
        if any(occupied) || playerThere, return; end
        T.x(i) = dest(1); T.y(i) = dest(2); T.ang(i) = dest(3);
        T.sec(i) = wd_sector(L, dest(1), dest(2));
        if ~isnan(T.z(i)), T.z(i) = L.secFloor(T.sec(i)); end
        if I.lines(L.lnSpecial(ln) + 1).once, L.lnSpecial(ln) = 0; end
    end

    function ok = canStand(i, info, nx, ny)
        ok = false;
        % Other solid things and the player.
        gap = T.r + info.r;
        block = T.solid & abs(T.x - nx) < gap & abs(T.y - ny) < gap;
        block(i) = false;
        if any(block), return; end
        if ~p.dead && abs(p.x - nx) < PLAYER_R + info.r && abs(p.y - ny) < PLAYER_R + info.r
            return;
        end
        % Lines the monster's body would touch.
        t = max(0, min(1, ((nx - L.lnX1) .* L.lnDX + (ny - L.lnY1) .* L.lnDY) ./ L.lnLen2));
        hit = find((L.lnX1 + t .* L.lnDX - nx).^2 + (L.lnY1 + t .* L.lnDY - ny).^2 < info.r^2);
        if isempty(hit)
            ok = true;
        else
            floorZ = L.secFloor(T.sec(i));
            tooLow = L.lnGap(hit) < info.h;
            tall = L.lnMaxFloor(hit) - floorZ > 24;
            drop = floorZ - L.lnMinFloor(hit) > 24;
            if info.fly
                zb = T.z(i);
                tall = L.lnMaxFloor(hit) > zb + 24;
                top = L.lnMaxFloor(hit) + L.lnGap(hit);
                tall = tall | top < zb + info.h;
                drop = false(size(hit));
            end
            blocked = L.lnBlock(hit) | L.lnMonBlock(hit) | tooLow | tall | drop;
            if any(blocked)
                % A monster shoved against a door tries to open it.
                doors = hit(blocked & L.lnSpecial(hit) > 0);
                for k = doors'
                    side = (T.x(i) - L.lnX1(k)) * L.lnDY(k) - (T.y(i) - L.lnY1(k)) * L.lnDX(k);
                    if side > 0
                        [L, W] = wd_specials('monsteruse', L, W, [], k);
                    end
                end
                return;
            end
            ok = true;
        end
    end

    function newChaseDir(i, info, dx, dy)
        % Prefer the diagonal towards the player, then the axes, then anything
        % else, keeping an about-turn as the last resort.
        old = T.dir(i);
        turnaround = mod(old + 4, 8);
        cand = [];
        ex = 0; ey = 0;
        if dx > 10, ex = 1; elseif dx < -10, ex = -1; end
        if dy > 10, ey = 1; elseif dy < -10, ey = -1; end
        if ex ~= 0 && ey ~= 0, cand(end + 1) = dirOf(ex, ey); end
        if abs(dy) > abs(dx)
            pair = [dirOf(0, ey), dirOf(ex, 0)];
        else
            pair = [dirOf(ex, 0), dirOf(0, ey)];
        end
        cand = [cand, pair(pair >= 0), old];
        others = mod(floor(rand * 8) + (0:7), 8);
        cand = [cand, others];
        tried = false(1, 8);
        for c = cand
            if c == turnaround || c < 0 || tried(c + 1), continue; end
            tried(c + 1) = true;
            if stepDir(i, info, c)
                T.moveCount(i) = floor(rand * 16);
                return;
            end
        end
        if stepDir(i, info, turnaround)
            T.moveCount(i) = floor(rand * 16);
        else
            T.moveCount(i) = 0;
        end
    end

    function d = dirOf(ex, ey)
        if ex == 0 && ey == 0
            d = -1;
        else
            d = mod(round(atan2(ey, ex) / (pi / 4)), 8);
        end
    end

    function stepAttack(i, info, frames, fireAt, isMelee)
        T.idx(i) = T.idx(i) + 1;
        if T.idx(i) > numel(frames)
            T.st(i) = 2; T.idx(i) = 1; T.tic(i) = 1;
            T.bright(i) = false;
            T.attacked(i) = true;
            return;
        end
        T.fr(i) = frames(T.idx(i)) - 'A' + 1;
        T.tic(i) = 8;
        [tx, ty] = targetSpot(targetRow(i));
        T.ang(i) = atan2(ty - T.y(i), tx - T.x(i));
        T.bright(i) = false;
        if any(T.idx(i) == fireAt)
            if isMelee
                meleeHit(i, info);
            else
                rangedAttack(i, info);
            end
        end
    end

    function meleeHit(i, info)
        r = targetRow(i);
        [tx, ty, ~, ~, radius] = targetSpot(r);
        d = hypot(tx - T.x(i), ty - T.y(i));
        sfx(info.sndMelee, T.x(i), T.y(i));
        if d >= 64 + radius, return; end
        dmg = (1 + floor(rand * info.meleeDmg(2))) * info.meleeDmg(1);
        if r > 0
            hurtThing(r, dmg, T.uid(i));
        elseif ~p.dead
            hurtPlayer(dmg);
        end
    end

    function rangedAttack(i, info)
        r = targetRow(i);
        if r == 0 && p.dead, return; end
        sfx(info.sndAttack, T.x(i), T.y(i));
        bz = L.secFloor(T.sec(i));
        if ~isnan(T.z(i)), bz = T.z(i); end
        z = bz + 32;
        [tx, ty, feet, h] = targetSpot(r);
        dx = tx - T.x(i); dy = ty - T.y(i);
        d = max(1, hypot(dx, dy));
        a = atan2(dy, dx);
        aimZ = feet + 28;
        if r > 0, aimZ = feet + h / 2; end
        slope = (aimZ - z) / d;
        switch info.attack
            case 'bullet'
                T.bright(i) = true;
                for k = 1:info.bullets
                    spread = (rand - rand) * pi / 8;
                    fireRay(T.x(i), T.y(i), z, a + spread, slope, 2048, (1 + floor(rand * 5)) * 3, T.uid(i));
                end
            case 'missile'
                spawnMissile(info.proj, T.x(i), T.y(i), z, a, slope, T.uid(i), T.sec(i));
            case 'charge'
                T.vx(i) = cos(a) * 20; T.vy(i) = sin(a) * 20;
                T.st(i) = 8; T.tic(i) = 1; T.idx(i) = 0;
        end
    end

    function skullCharge(i, info)
        T.idx(i) = T.idx(i) + 1;
        T.tic(i) = 1;
        nx = T.x(i) + T.vx(i); ny = T.y(i) + T.vy(i);
        r = targetRow(i);
        if r > 0 && abs(T.x(r) - nx) < T.r(r) + info.r && abs(T.y(r) - ny) < T.r(r) + info.r
            hurtThing(r, (1 + floor(rand * info.meleeDmg(2))) * info.meleeDmg(1), T.uid(i));
            T.st(i) = 2;
            return;
        end
        if abs(p.x - nx) < PLAYER_R + info.r && abs(p.y - ny) < PLAYER_R + info.r && ~p.dead
            hurtPlayer((1 + floor(rand * info.meleeDmg(2))) * info.meleeDmg(1));
            T.st(i) = 2;
            return;
        end
        if T.idx(i) > 40 || ~canStand(i, info, nx, ny)
            T.st(i) = 2;
            return;
        end
        T.x(i) = nx; T.y(i) = ny;
        T.sec(i) = wd_sector(L, nx, ny);
    end

    function hurtThing(i, dmg, source)
        % SOURCE is the uid of the monster that did it, or 0 for the player. A monster
        % turns on its attacker, unless it was given a new enemy very recently.
        if T.hp(i) <= 0, return; end
        if source ~= T.uid(i) && T.threshold(i) == 0
            T.target(i) = source;
            T.threshold(i) = 100;
        end
        T.hp(i) = T.hp(i) - dmg;
        if T.st(i) == 1
            T.heard(i) = false;
        end
        if T.hp(i) <= 0
            killThing(i);
            return;
        end
        if T.mon(i) == 0, return; end
        info = I.mon(T.mon(i));
        if info.speed == 0, return; end
        T.justHit(i) = true;
        if T.st(i) ~= 6 && T.st(i) ~= 7
            if rand * 256 < info.pain && ~isempty(info.painF)
                T.st(i) = 5; T.tic(i) = 6;
                T.fr(i) = info.painF(1) - 'A' + 1;
                sfx(info.sndPain, T.x(i), T.y(i));
            elseif T.st(i) == 1
                T.st(i) = 2; T.tic(i) = 1;
            end
        end
    end

    function killThing(i)
        info = I.mon(T.mon(i));
        sfx(info.sndDeath, T.x(i), T.y(i));
        T.hp(i) = 0;
        T.idx(i) = 1;
        T.tic(i) = 5;
        T.st(i) = 6;
        if T.type(i) == I.barrelType
            T.spr(i) = L.sprId('BEXP');
            T.bright(i) = true;
            T.fr(i) = 1;
            T.solid(i) = false;
            return;
        end
        T.solid(i) = false;
        T.fr(i) = info.death(1) - 'A' + 1;
        if T.type(i) ~= I.lostSoulType, p.kills = p.kills + 1; end
        checkBossRule(i);
        if T.type(i) == 3004
            dropItem(i, 2007);
        elseif T.type(i) == 9
            dropItem(i, 2001);
        end
    end

    function checkBossRule(i)
        for k = 1:size(I.bossRules, 1)
            matches = strcmp(L.mapName, I.bossRules{k, 1}) && T.type(i) == I.bossRules{k, 2};
            if matches && ~any(T.type == T.type(i) & T.hp > 0)
                [L, W] = wd_specials('boss', L, W, [], I.bossRules{k, 3});
            end
        end
    end

    function dropItem(i, itemType)
        q = find(I.itemTypes == itemType, 1);
        if itemType == 2007, spr = 'CLIP'; else, spr = 'SHOT'; end
        fn = fieldnames(T);
        n = numel(T.x) + 1;
        for f = 1:numel(fn)
            v = T.(fn{f});
            if islogical(v)
                v(n, 1) = false;
            else
                v(n, 1) = 0;
            end
            T.(fn{f}) = v;
        end
        T.z(n) = NaN; T.tic(n) = inf; T.idx(n) = 1; T.fr(n) = 1; T.r(n) = 20; T.h(n) = 16;
        T.x(n) = T.x(i); T.y(n) = T.y(i); T.sec(n) = T.sec(i);
        T.spr(n) = L.sprId(spr); T.item(n) = q; T.type(n) = itemType;
        T.uid(n) = L.nextUid;
        L.nextUid = L.nextUid + 1;
    end
end
