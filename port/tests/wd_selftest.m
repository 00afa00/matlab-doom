function wd_selftest(outDir, mapName)
%WD_SELFTEST  Load a real map, render views to PNG, check geometry, time it.
if nargin < 1, outDir = pwd; end
if nargin < 2, mapName = 'E1M1'; end
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
wad = fullfile(here, '..', '..', 'wad', 'freedoom1.wad');
W = 320; H = 200;

t = tic;
L = wd_loadwad(wad, mapName);
fprintf('load %s: %.2f s | sectors %d, segs %d, nodes %d, things %d, textures+sprites %d, missing tex %d, atlas %.1f MB\n', ...
    mapName, toc(t), L.nSectors, numel(L.sgV1), numel(L.ndX), numel(L.things.x), ...
    numel(L.texW), L.missingTextures, numel(L.atlas) / 1e6);

sec = wd_sector(L, L.startX, L.startY);
cam = struct('x', L.startX, 'y', L.startY, 'z', L.secFloor(sec) + 41, 'ang', L.startAng);
assert(L.secCeil(sec) > L.secFloor(sec), 'player start is in a closed sector');
fprintf('start: (%g, %g) angle %.0f deg, sector %d floor %g ceil %g\n', cam.x, cam.y, rad2deg(cam.ang), sec, L.secFloor(sec), L.secCeil(sec));

[FB, st] = wd_render(L, cam, W, H);
assert(isequal(size(FB), [H W]) && isa(FB, 'uint8'), 'bad frame');
imwrite(FB, L.palette, fullfile(outDir, sprintf('%s_start.png', mapName)));
fprintf('frame: nodes %d, segs %d, open columns %d, black pixels %.1f%%\n', st.nodes, st.segs, st.openCols, 100 * mean(FB(:) == 0));

views = [0.5 * pi, pi, 1.5 * pi];
for i = 1:3
    c2 = cam; c2.ang = cam.ang + views(i);
    imwrite(wd_render(L, c2, W, H), L.palette, fullfile(outDir, sprintf('%s_turn%d.png', mapName, i)));
end

t = tic; N = 30; wk = 0; px = 0;
for i = 1:N
    c2 = cam; c2.ang = cam.ang + 2 * pi * i / N;
    [~, st] = wd_render(L, c2, W, H);
    wk = wk + st.walkMs; px = px + st.pixelMs;
end
fprintf('render: %.1f ms/frame (BSP %.1f, pixels %.1f)\n', toc(t) / N * 1000, wk / N, px / N);
% Random walk: the player must move, and must never leave the sectors that are
% connected to the start on foot. Reaching any other sector means clipping a wall.
reach = false(L.nSectors, 1); reach(sec) = true; q = sec;
two = L.sgBack > 0; A = L.sgFront(two); B = L.sgBack(two);
while ~isempty(q)
    c = q(end); q(end) = [];
    for j = unique([B(A == c); A(B == c)])'
        if ~reach(j) && L.secFloor(j) - L.secFloor(c) <= 24 && ...
                min(L.secCeil(j), L.secCeil(c)) - max(L.secFloor(j), L.secFloor(c)) >= 56
            reach(j) = true; q(end+1) = j; %#ok<AGROW>
        end
    end
end
rng(7, 'twister');
p = cam; visited = false(L.nSectors, 1); pathLen = 0;
in = struct('fwd', 1, 'strafe', 0, 'turn', 0, 'run', 1);
for i = 1:6000
    if mod(i, 25) == 1
        in.fwd = randi([0 1]); in.strafe = randi([-1 1]); in.turn = randi([-1 1]);
    end
    old = [p.x, p.y];
    p = wd_move(L, p, in, 1/30);
    pathLen = pathLen + hypot(p.x - old(1), p.y - old(2));
    s = wd_sector(L, p.x, p.y);
    visited(s) = true;
    assert(reach(s), 'clipped through a wall into sector %d at step %d', s, i);
end
assert(pathLen > 1000, 'player barely moved: %.0f units', pathLen);
fprintf('walk: %.0f units, %d sectors visited, %d of %d reachable with doors closed\n', ...
    pathLen, sum(visited), sum(reach), L.nSectors);
disp('selftest OK');
end
