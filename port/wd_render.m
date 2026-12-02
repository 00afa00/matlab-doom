function [FB, stats] = wd_render(L, cam, W, H)
%WD_RENDER  Draw one frame of a Doom map. FB is an H-by-W uint8 palette image.
%   The BSP tree is walked front to back while per-column open ranges track
%   what is still visible. Geometry only emits vertical spans; all pixels are
%   then produced in a few large vectorised passes, which is what makes this
%   fast enough in MATLAB. A depth buffer handles sprites and masked textures.
%   CAM has fields x, y, z, ang. STATS.seenSegs lists the wall pieces drawn.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

t0 = tic;
px = cam.x; py = cam.y; pz = cam.z; ang = cam.ang;
f = W / 2; cx = W / 2; cy = H / 2; nearZ = 1;
fx = cos(ang); fy = sin(ang);
rx = fy; ry = -fx;                         % right-hand vector of the view

dX = L.vx - px; dY = L.vy - py;
VT = dX * rx + dY * ry;
VZ = dX * fx + dY * fy;

top = ones(W, 1);
bot = H * ones(W, 1);
wallC = cell(4096, 1); nWall = 0;
planeC = cell(8192, 1); nPlane = 0;
maskC = cell(1024, 1); nMask = 0;

secFloor = L.secFloor; secCeil = L.secCeil; secLight = L.secLight;
secFP = L.secFloorPic; secCP = L.secCeilPic;
sgV1 = L.sgV1; sgV2 = L.sgV2; sgFront = L.sgFront; sgBack = L.sgBack;
sgU0 = L.sgU0; sgLen = L.sgLen; sgRow = L.sgRowOff; sgCon = L.sgContrast;
sgUp = L.sgUpper; sgLo = L.sgLower; sgMid = L.sgMid;
sgPT = L.sgPegTop; sgPB = L.sgPegBot;
texOff = L.texOff; texW = L.texW; texH = L.texH;
texFrame = L.texFrame;
ndX = L.ndX; ndY = L.ndY; ndDX = L.ndDX; ndDY = L.ndDY;
ndChild = L.ndChild; ndBox = L.ndBox;
ssFirst = L.ssFirst; ssCount = L.ssCount;

nodeCount = numel(ndX);
stackNode = zeros(256, 1); stackBox = zeros(256, 1);
sp = 1; stackNode(1) = nodeCount; stackBox(1) = 0;
nodesVisited = 0; segsDrawn = 0;
seenSegs = zeros(1024, 1);
openCols = W;

%% ---- BSP walk, nearest geometry first ----
while sp > 0 && openCols > 0
    n = stackNode(sp); b = stackBox(sp); sp = sp - 1;

    if b > 0 && ~boxVisible(ndBox, b)
        continue;
    end

    if n > 0
        nodesVisited = nodesVisited + 1;
        dpx = px - ndX(n); dpy = py - ndY(n);
        if dpx * ndDY(n) - dpy * ndDX(n) > 0      % camera right of the partition
            nearI = 1; farI = 2;
        else
            nearI = 2; farI = 1;
        end
        sp = sp + 1; stackNode(sp) = ndChild(n, farI);  stackBox(sp) = 2 * (n - 1) + farI;
        sp = sp + 1; stackNode(sp) = ndChild(n, nearI); stackBox(sp) = 2 * (n - 1) + nearI;
        continue;
    end

    % --- Leaf: draw this subsector's segs ---
    ss = -n;
    for s = ssFirst(ss) : ssFirst(ss) + ssCount(ss) - 1
        v1 = sgV1(s); v2 = sgV2(s);
        z1 = VZ(v1); z2 = VZ(v2);
        if z1 < nearZ && z2 < nearZ, continue; end
        t1 = VT(v1); t2 = VT(v2);
        u1 = sgU0(s); u2 = u1 + sgLen(s);
        if z1 < nearZ
            a = (nearZ - z1) / (z2 - z1);
            t1 = t1 + a * (t2 - t1); u1 = u1 + a * (u2 - u1); z1 = nearZ;
        elseif z2 < nearZ
            a = (nearZ - z1) / (z2 - z1);
            t2 = t1 + a * (t2 - t1); u2 = u1 + a * (u2 - u1); z2 = nearZ;
        end
        iz1 = 1 / z1; iz2 = 1 / z2;
        sx1 = cx + t1 * iz1 * f;
        sx2 = cx + t2 * iz2 * f;
        if sx2 <= sx1, continue; end               % facing away
        xa = max(1, ceil(sx1 + 0.5));
        xb = min(W, ceil(sx2 + 0.5) - 1);
        if xa > xb, continue; end
        x = (xa:xb)';
        t = top(x); bb = bot(x);
        if ~any(t <= bb), continue; end
        segsDrawn = segsDrawn + 1;
        seenSegs(segsDrawn) = s;

        sc = (x - 0.5 - sx1) / (sx2 - sx1);
        iz = iz1 + sc * (iz2 - iz1);
        u = (u1 * iz1 + sc * (u2 * iz2 - u1 * iz1)) ./ iz;
        fiz = f * iz;

        F = sgFront(s); B = sgBack(s);
        Ff = secFloor(F); Fc = secCeil(F); fPic = secFP(F); cPic = secCP(F);
        light = secLight(F);
        li = max(0, min(15, floor(light / 16) + sgCon(s)));
        startmap = (15 - li) * 4;
        cm = max(0, min(31, floor(startmap - 8 * fiz)));
        hasBack = B > 0;
        if hasBack
            Bc = secCeil(B); Bf = secFloor(B);
            bothSky = cPic == 0 && secCP(B) == 0;
            if bothSky && Bc < Fc, Fc = Bc; end        % sky hack: no upper wall
        end

        cr = ceil(cy - (Fc - pz) * fiz + 0.5);         % first wall row
        fr = ceil(cy - (Ff - pz) * fiz + 0.5) - 1;     % last wall row

        % Ceiling and floor planes bordering this seg.
        if cPic == 0 || pz < Fc
            r2 = min(cr - 1, bb);
            if any(t <= r2)
                nPlane = nPlane + 1;
                planeC{nPlane} = [x, t, r2, repmat([Fc, cPic, light], numel(x), 1)];
            end
        end
        if pz > Ff
            r1 = max(fr + 1, t);
            if any(r1 <= bb)
                nPlane = nPlane + 1;
                planeC{nPlane} = [x, r1, bb, repmat([Ff, fPic, light], numel(x), 1)];
            end
        end

        wt = max(cr, t);
        wb = min(fr, bb);

        if ~hasBack
            k = sgMid(s);
            if k > 0
                k = texFrame(k);
                if sgPB(s), tt = Ff + texH(k); else, tt = Fc; end
                nWall = nWall + 1;
                wallC{nWall} = wallSpans(x, wt, wb, u, fiz, texOff(k), texW(k), texH(k), tt, sgRow(s), pz, cy, cm, f);
            end
            top(x) = H + 1;
            bot(x) = 0;
        else
            bcr = ceil(cy - (Bc - pz) * fiz + 0.5);
            bfr = ceil(cy - (Bf - pz) * fiz + 0.5) - 1;
            newTop = wt;
            newBot = wb;
            if Bc < Fc
                newTop = max(wt, bcr);
                k = sgUp(s);
                if k > 0
                    k = texFrame(k);
                    if sgPT(s), tt = Fc; else, tt = Bc + texH(k); end
                    nWall = nWall + 1;
                    wallC{nWall} = wallSpans(x, wt, min(bcr - 1, wb), u, fiz, texOff(k), texW(k), texH(k), tt, sgRow(s), pz, cy, cm, f);
                end
            end
            if Bf > Ff
                newBot = min(wb, bfr);
                k = sgLo(s);
                if k > 0
                    k = texFrame(k);
                    if sgPB(s), tt = Fc; else, tt = Bf; end
                    nWall = nWall + 1;
                    wallC{nWall} = wallSpans(x, max(bfr + 1, wt), wb, u, fiz, texOff(k), texW(k), texH(k), tt, sgRow(s), pz, cy, cm, f);
                end
            end
            top(x) = newTop;
            bot(x) = newBot;

            k = sgMid(s);
            if k > 0                                   % masked middle texture
                k = texFrame(k);
                if sgPB(s)
                    tt = max(Ff, Bf) + texH(k) + sgRow(s);
                else
                    tt = min(Fc, Bc) + sgRow(s);
                end
                r1 = max(newTop, ceil(cy - (tt - pz) * fiz + 0.5));
                r2 = min(newBot, ceil(cy - (tt - texH(k) - pz) * fiz + 0.5) - 1);
                nMask = nMask + 1;
                maskC{nMask} = wallSpans(x, r1, r2, u, fiz, texOff(k), texW(k), texH(k), tt, 0, pz, cy, cm, f);
            end
        end
    end
    openCols = sum(top <= bot);
end
tWalk = toc(t0);

%% ---- Pixel passes ----
t1 = tic;
FB = zeros(H, W, 'uint8');
Z = inf(H, W);
CM = L.CM; atlas = L.atlas;

if nWall > 0
    S = vertcat(wallC{1:nWall});
    if ~isempty(S)
        [pidx, ic, k] = expand(S(:, 1), S(:, 2), S(:, 3), H);
        h = S(ic, 7);
        pix = atlas(S(ic, 4) + mod(floor(S(ic, 5) + k .* S(ic, 6)), h) + 1);
        FB(pidx) = CM(double(pix) + 1 + 256 * S(ic, 8));
        Z(pidx) = S(ic, 9);
    end
end

if nPlane > 0
    S = vertcat(planeC{1:nPlane});
    keep = S(:, 2) <= S(:, 3);
    S = S(keep, :);
    sky = S(:, 5) == 0;

    % Sky: fixed to the view angle, never lit.
    if any(sky)
        Q = S(sky, :);
        [pidx, ic, k] = expand(Q(:, 1), Q(:, 2), Q(:, 3), H);
        st = L.skyTex;
        sh = texH(st);
        a = ang - atan((Q(ic, 1) - 0.5 - cx) / f);
        col = mod(floor(a / (2 * pi) * 1024), texW(st));
        row = mod(Q(ic, 2) + k - 1, sh);
        FB(pidx) = atlas(texOff(st) + col * sh + row + 1);
    end

    % Textured floors and ceilings: world position per pixel.
    Q = S(~sky, :);
    if ~isempty(Q)
        [pidx, ic, k] = expand(Q(:, 1), Q(:, 2), Q(:, 3), H);
        rows = Q(ic, 2) + k;
        z = (Q(ic, 4) - pz) * f ./ (cy - (rows - 0.5));
        kx = (Q(ic, 1) - 0.5 - cx) / f;
        wx = px + z .* (fx + kx * rx);
        wy = py + z .* (fy + kx * ry);
        fi = (L.flatFrame(Q(ic, 5)) - 1) * 4096 + mod(floor(-wy), 64) * 64 + mod(floor(wx), 64) + 1;
        startmap = (15 - floor(Q(ic, 6) / 16)) * 4;
        cmF = max(0, min(31, floor(startmap - 8 * f ./ z)));
        FB(pidx) = CM(double(L.flats(fi)) + 1 + 256 * cmF);
        Z(pidx) = z;
    end
end

%% ---- Sprites ----
list = {L.things, L.missiles};
for li = 1:2
    th = list{li};
    if isempty(th.x), continue; end
    tdx = th.x - px; tdy = th.y - py;
    tz = tdx * fx + tdy * fy;
    tt = tdx * rx + tdy * ry;
    vis = find(tz > 4 & abs(tt) < tz + 200);
    if isempty(vis), continue; end
    % Which of the eight drawn rotations faces the camera. 3.5343 rad = 202.5 deg.
    rot = floor(mod(atan2(tdy(vis), tdx(vis)) - th.ang(vis) + 3.5343, 2 * pi) / (pi / 4)) + 1;
    ns = size(L.sprTex, 1);
    li2 = th.spr(vis) + (th.fr(vis) - 1) * ns + (rot - 1) * ns * 26;
    texv = L.sprTex(li2);
    flipv = L.sprFlip(li2);
    for v = 1:numel(vis)
        j = vis(v);
        k = texv(v);
        if k == 0, continue; end
        z = tz(j);
        sc = f / z;
        w = texW(k);
        if flipv(v)
            x1 = cx + (tt(j) - (w - L.texLeft(k))) * sc;
        else
            x1 = cx + (tt(j) - L.texLeft(k)) * sc;
        end
        x2 = x1 + w * sc;
        xa = max(1, ceil(x1 + 0.5));
        xb = min(W, ceil(x2 + 0.5) - 1);
        if xa > xb, continue; end
        sec = th.sec(j);
        if li == 1
            if th.hang(j)
                zTop = secCeil(sec);
            elseif isnan(th.z(j))
                zTop = secFloor(sec) + L.texTop(k);
            else
                zTop = th.z(j) + L.texTop(k);
            end
            bright = th.bright(j);
            fuzz = th.fuzz(j);
        else
            zTop = th.z(j) + L.texTop(k);
            bright = true;
            fuzz = false;
        end
        y = cy - (zTop - pz) * sc;
        r1 = max(1, ceil(y + 0.5));
        r2 = min(H, ceil(y + texH(k) * sc + 0.5) - 1);
        if r1 > r2, continue; end
        x = (xa:xb)';
        col = min(w - 1, max(0, floor((x - 0.5 - x1) / sc)));
        if flipv(v), col = w - 1 - col; end
        ucol = texOff(k) + col * texH(k);
        if fuzz
            cm = -1;
        elseif bright
            cm = 0;
        else
            startmap = (15 - floor(secLight(sec) / 16)) * 4;
            cm = max(0, min(31, floor(startmap - 8 * sc)));
        end
        m = numel(x);
        nMask = nMask + 1;
        maskC{nMask} = [x, repmat([r1, r2], m, 1), ucol, ...
            repmat([(r1 - 0.5 - y) / sc, 1 / sc, texH(k), cm, z], m, 1)];
    end
end

%% ---- Masked pass (sprites and see-through textures) ----
if nMask > 0
    S = vertcat(maskC{1:nMask});
    if ~isempty(S)
        [pidx, ic, k] = expand(S(:, 1), S(:, 2), S(:, 3), H);
        zm = S(ic, 9);
        front = zm < Z(pidx);
        pidx = pidx(front); ic = ic(front); k = k(front); zm = zm(front);
        h = S(ic, 7);
        ai = S(ic, 4) + min(h - 1, max(0, floor(S(ic, 5) + k .* S(ic, 6)))) + 1;
        solid = L.atlasMask(ai);
        pidx = pidx(solid); ai = ai(solid); ic = ic(solid); zm = zm(solid);
        cmap = S(ic, 8);
        fz = cmap < 0;                  % spectres darken whatever is behind them
        src = double(atlas(ai));
        src(fz) = double(FB(pidx(fz)));
        cmap(fz) = 6;
        FB(pidx) = CM(src + 1 + 256 * cmap);
        Z(pidx) = zm;
    end
end
tPix = toc(t1);

if nargout > 1
    stats = struct('walkMs', tWalk * 1000, 'pixelMs', tPix * 1000, ...
        'nodes', nodesVisited, 'segs', segsDrawn, 'openCols', openCols, ...
        'seenSegs', seenSegs(1:segsDrawn));
end

%% ---- Nested: can anything in this BSP box still be seen? ----
    function vis = boxVisible(boxes, row)
        bt = boxes(row, 1); bbm = boxes(row, 2); bl = boxes(row, 3); br = boxes(row, 4);
        if px >= bl && px <= br && py >= bbm && py <= bt
            vis = true;
            return;
        end
        xs = [bl br bl br] - px;
        ys = [bt bt bbm bbm] - py;
        zz = xs * fx + ys * fy;
        if all(zz < nearZ)
            vis = false;
            return;
        end
        if any(zz < nearZ)
            vis = true;                       % crosses the near plane: be conservative
            return;
        end
        sxv = cx + (xs * rx + ys * ry) ./ zz * f;
        a1 = max(1, floor(min(sxv)));
        a2 = min(W, ceil(max(sxv)));
        vis = a1 <= a2 && any(top(a1:a2) <= bot(a1:a2));
    end
end

%% ===================== local helpers =====================
function s = wallSpans(x, r1, r2, u, fiz, off, w, h, texTop, rowOff, pz, cy, cm, f)
%WALLSPANS  Columns of one wall piece as rows of the span table:
%   x r1 r2 atlasColumnBase v0 dv texHeight colormap depth
keep = r1 <= r2;
if ~any(keep)
    s = zeros(0, 9);
    return;
end
x = x(keep); r1 = r1(keep); r2 = r2(keep); u = u(keep); fiz = fiz(keep); cm = cm(keep);
dv = 1 ./ fiz;
worldZ = pz + (cy - (r1 - 0.5)) .* dv;
v0 = texTop - worldZ + rowOff;
s = [x, r1, r2, off + mod(floor(u), w) * h, v0, dv, h * ones(numel(x), 1), cm, f ./ fiz];
end

function [pidx, ic, k] = expand(x, r1, r2, H)
%EXPAND  Turn vertical spans into pixel lists. k is the 0-based row inside a span.
n = r2 - r1 + 1;
pos = n > 0;
if ~all(pos)
    idx = find(pos);
    n = n(idx);
else
    idx = (1:numel(n))';
end
N = sum(n);
ic0 = repelem((1:numel(n))', n);
cs = cumsum(n);
k = (1:N)' - (cs(ic0) - n(ic0)) - 1;
ic = idx(ic0);
pidx = (x(ic) - 1) * H + r1(ic) + k;
end
