function L = wd_loadwad(wadPath, mapName, extraSprites, skill)
%WD_LOADWAD  Read one map and the graphics it uses from a Doom-format WAD.
%   L = WD_LOADWAD(PATH, 'E1M1') returns a struct of plain numeric arrays that
%   the renderer can index quickly. Only textures, flats and sprites the map
%   actually references are decoded. EXTRASPRITES lists more sprite families to load.
%   SKILL is 1 to 5, default 3, and decides which things are placed on the map.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if nargin < 3, extraSprites = {}; end
if nargin < 4, skill = 3; end
I = wd_info();

fid = fopen(wadPath, 'rb');
assert(fid > 0, 'wd_loadwad:open', 'Cannot open WAD: %s', wadPath);
b = fread(fid, inf, '*uint8');
fclose(fid);

assert(numel(b) >= 12, 'wd_loadwad:size', ...
    'WAD file is too small (%d bytes), it may be an incomplete copy: %s', numel(b), wadPath);
magic = char(b(1:4)');
assert(any(strcmp(magic, {'IWAD', 'PWAD'})), 'wd_loadwad:magic', 'Not a WAD file.');
nLumps = double(typecast(b(5:8), 'int32'));
dirOff = double(typecast(b(9:12), 'int32'));
D    = reshape(b(dirOff + 1 : dirOff + 16 * nLumps), 16, nLumps);
pos  = double(typecast(reshape(D(1:4, :), [], 1), 'int32'));
sz   = double(typecast(reshape(D(5:8, :), [], 1), 'int32'));
names = cell(nLumps, 1);
idx = containers.Map('KeyType', 'char', 'ValueType', 'double');
for i = 1:nLumps
    names{i} = cleanName(D(9:16, i));
    idx(names{i}) = i;                      % later lumps override earlier ones
end
lump = @(i) b(pos(i) + 1 : pos(i) + sz(i));

%% ---- Map lumps ----
assert(isKey(idx, mapName), 'wd_loadwad:map', 'Map %s not found in WAD.', mapName);
mi = idx(mapName);
order = {'THINGS', 'LINEDEFS', 'SIDEDEFS', 'VERTEXES', 'SEGS', 'SSECTORS', 'NODES', 'SECTORS'};
for k = 1:numel(order)
    assert(strcmp(names{mi + k}, order{k}), 'wd_loadwad:layout', ...
        'Expected %s after %s, found %s.', order{k}, mapName, names{mi + k});
end
rec = @(k, n) reshape(lump(mi + k), n, []);

r = rec(4, 4);
L.vx = i16(r, 0);
L.vy = i16(r, 2);

r = rec(8, 26);
L.secFloor = i16(r, 0);
L.secCeil  = i16(r, 2);
L.secLight = i16(r, 20);
L.secSpecial = u16(r, 22);
L.secTag = u16(r, 24);
nSec = size(r, 2);
floorNames = fixedNames(r, 4);
ceilNames  = fixedNames(r, 12);

r = rec(3, 30);
sideX = i16(r, 0);
sideY = i16(r, 2);
upperN = fixedNames(r, 4);
lowerN = fixedNames(r, 12);
midN   = fixedNames(r, 20);
sideSec = u16(r, 28) + 1;

r = rec(2, 14);
lnV1 = u16(r, 0) + 1;
lnV2 = u16(r, 2) + 1;
lnFlags = u16(r, 4);
L.lnSpecial = u16(r, 6);
L.lnTag = u16(r, 8);
lnSide = [u16(r, 10), u16(r, 12)];          % 65535 = no side

r = rec(5, 12);
sgV1 = u16(r, 0) + 1;
sgV2 = u16(r, 2) + 1;
sgLine = u16(r, 6) + 1;
sgSideIdx = u16(r, 8);
sgOff = i16(r, 10);

r = rec(6, 4);
L.ssCount = u16(r, 0);
L.ssFirst = u16(r, 2) + 1;

nodeBytes = lump(mi + 7);
assert(~isequal(char(nodeBytes(1:min(4, end))'), 'XNOD'), 'wd_loadwad:nodes', ...
    'Extended (XNOD) node format is not supported.');
r = reshape(nodeBytes, 28, []);
L.ndX = i16(r, 0);  L.ndY = i16(r, 2);
L.ndDX = i16(r, 4); L.ndDY = i16(r, 6);
nNodes = size(r, 2);
L.ndBox = zeros(2 * nNodes, 4);             % row 2n-1 right child, 2n left child
L.ndBox(1:2:end, :) = [i16(r, 8),  i16(r, 10), i16(r, 12), i16(r, 14)];
L.ndBox(2:2:end, :) = [i16(r, 16), i16(r, 18), i16(r, 20), i16(r, 22)];
L.ndChild = [childCode(u16(r, 24)), childCode(u16(r, 26))];

r = rec(1, 10);
thX = i16(r, 0); thY = i16(r, 2); thAng = i16(r, 4);
thType = u16(r, 6); thFlags = u16(r, 8);

%% ---- Palette and light maps ----
pal = lump(idx('PLAYPAL'));
nPal = floor(numel(pal) / 768);
L.palettes = permute(reshape(double(pal(1 : nPal * 768)), 3, 256, nPal), [2 1 3]) / 255;
L.palette = L.palettes(:, :, 1);
L.CM = lump(idx('COLORMAP'));
assert(numel(L.CM) >= 256 * 34, 'wd_loadwad:colormap', 'COLORMAP lump too small.');

%% ---- Flats ----
allFlats = unique([floorNames; ceilNames]);
allFlats(strcmp(allFlats, 'F_SKY1')) = [];
% Animated flats need every picture of their sequence.
flatSeqs = cell(0, 1);
for k = 1:size(I.animFlats, 1)
    if ~isKey(idx, I.animFlats{k, 1}) || ~isKey(idx, I.animFlats{k, 2}), continue; end
    seq = names(idx(I.animFlats{k, 1}) : idx(I.animFlats{k, 2}));
    if any(ismember(seq, allFlats))
        flatSeqs{end + 1, 1} = seq; %#ok<AGROW>
        allFlats = union(allFlats, seq);
    end
end
flatData = zeros(4096, numel(allFlats), 'uint8');
for k = 1:numel(allFlats)
    assert(isKey(idx, allFlats{k}), 'wd_loadwad:flat', 'Missing flat %s.', allFlats{k});
    d = lump(idx(allFlats{k}));
    flatData(:, k) = d(1:4096);
end
L.flats = flatData(:);
L.secFloorPic = flatIds(floorNames, allFlats);    % 0 means sky
L.secCeilPic  = flatIds(ceilNames, allFlats);
L.flatFrame = (1:numel(allFlats))';         % which picture shows in place of each flat
L.flatAnim = cellfun(@(seq) flatIds(seq, allFlats), flatSeqs, 'UniformOutput', false);

%% ---- Wall textures ----
pnames = lump(idx('PNAMES'));
nP = double(typecast(pnames(1:4), 'int32'));
patchNames = cell(nP, 1);
for k = 1:nP
    patchNames{k} = cleanName(pnames(4 + (k-1)*8 + (1:8)));
end
defs = containers.Map('KeyType', 'char', 'ValueType', 'any');
texOrder = {};
for t = {'TEXTURE1', 'TEXTURE2'}
    if isKey(idx, t{1})
        d = lump(idx(t{1}));
        n = double(typecast(d(1:4), 'int32'));
        offs = double(typecast(d(5 : 4 + 4*n), 'int32'));
        for k = 1:n
            nm = cleanName(d(offs(k) + (1:8)));
            defs(nm) = {d, offs(k)};
            texOrder{end + 1, 1} = nm; %#ok<AGROW>
        end
    end
end

skyName = 'SKY1';
if numel(mapName) == 4 && mapName(1) == 'E'
    candidate = ['SKY', mapName(2)];
    if isKey(defs, candidate), skyName = candidate; end
end

usedTex = unique([upperN; lowerN; midN; {skyName}]);
usedTex(strcmp(usedTex, '-')) = [];
usedTex(cellfun(@isempty, usedTex)) = [];
missing = ~cellfun(@(n) isKey(defs, n), usedTex);
usedTex(missing) = [];

% Switches change picture when pressed, so load the other state of each one.
isSw = startsWith(usedTex, 'SW1') | startsWith(usedTex, 'SW2');
partners = cellfun(@switchPartner, usedTex(isSw), 'UniformOutput', false);
partners = partners(cellfun(@(n) isKey(defs, n), partners));
usedTex = unique([usedTex; partners]);

% Animated textures need every picture of their sequence.
texSeqs = cell(0, 1);
for k = 1:size(I.animTextures, 1)
    a = find(strcmp(texOrder, I.animTextures{k, 1}), 1);
    z = find(strcmp(texOrder, I.animTextures{k, 2}), 1);
    if isempty(a) || isempty(z) || z < a, continue; end
    seq = texOrder(a:z);
    if any(ismember(seq, usedTex))
        texSeqs{end + 1, 1} = seq; %#ok<AGROW>
        usedTex = union(usedTex, seq);
    end
end

% Atlas pieces: every image stored column-major in one long vector.
nTexAll = numel(usedTex);
imgs  = cell(nTexAll, 1);
masks = cell(nTexAll, 1);
L.texW = zeros(nTexAll, 1); L.texH = zeros(nTexAll, 1);
L.texLeft = zeros(nTexAll, 1); L.texTop = zeros(nTexAll, 1);
patchCache = containers.Map('KeyType', 'char', 'ValueType', 'any');
for k = 1:nTexAll
    [imgs{k}, masks{k}] = composeTexture(defs(usedTex{k}), patchNames, idx, lump, patchCache);
    [L.texH(k), L.texW(k)] = size(imgs{k});
end

%% ---- Things and their sprites ----
isStart = thType == 1;
isTele = thType == 14;                      % where teleporters lead
L.teleX = thX(isTele); L.teleY = thY(isTele); L.teleAng = deg2rad(thAng(isTele));
assert(any(isStart), 'wd_loadwad:start', 'Map has no player 1 start.');
s = find(isStart, 1);
L.startX = thX(s); L.startY = thY(s); L.startAng = deg2rad(thAng(s));

L.info = I;
L.skill = skill;
[sprTypes, sprLumps, hanging] = spriteTable();
skillBit = 2;                               % things flagged for this difficulty
if skill <= 2, skillBit = 1; elseif skill >= 4, skillBit = 4; end
keep = bitand(thFlags, skillBit) > 0 & bitand(thFlags, 16) == 0 & ~isStart;
tKeep = find(keep);

% Which sprite families does this map need?
want = {'PUFF', 'BLUD', 'MISL', 'PLSS', 'PLSE', 'BFS1', 'BFE1', 'BEXP', 'CLIP', 'SHOT', 'BAL1', 'BAL2', 'BAL7'};
for k = tKeep'
    j = find(sprTypes == thType(k), 1);
    if ~isempty(j), want{end + 1} = sprLumps{j}(1:4); end %#ok<AGROW>
end
want = [want, extraSprites];
L.sprNames = unique(want(:));
nSpr = numel(L.sprNames);
sprId = containers.Map(L.sprNames, num2cell(1:nSpr));

% Every rotation of every frame. Lump names: NAME F R [F2 R2], where the optional
% second pair means the same picture mirrored.
L.sprTex = zeros(nSpr, 26, 8);
L.sprFlip = false(nSpr, 26, 8);
first = idx('S_START') + 1; last = idx('S_END') - 1;
for li = first:last
    nm = names{li};
    if numel(nm) < 6 || ~isKey(sprId, nm(1:4)), continue; end
    sid = sprId(nm(1:4));
    [img, mask, lo, to] = wd_decodepatch(lump(li));
    imgs{end + 1, 1} = img;     %#ok<AGROW>
    masks{end + 1, 1} = mask;   %#ok<AGROW>
    L.texW(end + 1, 1) = size(img, 2);
    L.texH(end + 1, 1) = size(img, 1);
    L.texLeft(end + 1, 1) = lo;
    L.texTop(end + 1, 1) = to;
    tid = numel(imgs);
    [L.sprTex, L.sprFlip] = setRot(L.sprTex, L.sprFlip, sid, nm(5), nm(6), tid, false);
    if numel(nm) >= 8
        [L.sprTex, L.sprFlip] = setRot(L.sprTex, L.sprFlip, sid, nm(7), nm(8), tid, true);
    end
end

% Pictures drawn directly on screen: weapons and the status bar.
L.pics = containers.Map('KeyType', 'char', 'ValueType', 'any');
guns = unique([{I.weap.gun}, {I.weap.flash}]);
guns(cellfun(@isempty, guns)) = [];
for li = first:last
    nm = names{li};
    if numel(nm) >= 6 && any(strcmp(nm(1:4), guns))
        L.pics(nm) = picStruct(lump(li));
    end
end
hudNames = [{'STBAR', 'STARMS', 'STTPRCNT', 'STFDEAD0'}, ...
    arrayfun(@(k) sprintf('STTNUM%d', k), 0:9, 'UniformOutput', false), ...
    arrayfun(@(k) sprintf('STYSNUM%d', k), 0:9, 'UniformOutput', false), ...
    arrayfun(@(k) sprintf('STGNUM%d', k), 0:9, 'UniformOutput', false), ...
    arrayfun(@(k) sprintf('STKEYS%d', k), 0:5, 'UniformOutput', false), ...
    arrayfun(@(k) sprintf('STFST%d1', k), 0:4, 'UniformOutput', false)];
for k = 1:numel(hudNames)
    if isKey(idx, hudNames{k}), L.pics(hudNames{k}) = picStruct(lump(idx(hudNames{k}))); end
end

% The thing table: one row per object, fields are parallel column vectors.
n = 0;
cap = numel(tKeep);
T = struct('x', zeros(cap, 1), 'y', zeros(cap, 1), 'z', nan(cap, 1), 'ang', zeros(cap, 1), ...
    'type', zeros(cap, 1), 'spr', zeros(cap, 1), 'fr', ones(cap, 1), 'bright', false(cap, 1), ...
    'fuzz', false(cap, 1), 'hang', false(cap, 1), 'sec', zeros(cap, 1), 'solid', false(cap, 1), ...
    'r', 20 * ones(cap, 1), 'h', 16 * ones(cap, 1), 'item', zeros(cap, 1), 'mon', zeros(cap, 1), ...
    'hp', zeros(cap, 1), 'st', zeros(cap, 1), 'tic', inf(cap, 1), 'idx', ones(cap, 1), ...
    'dir', zeros(cap, 1), 'moveCount', zeros(cap, 1), 'reaction', zeros(cap, 1), ...
    'justHit', false(cap, 1), 'attacked', false(cap, 1), 'ambush', false(cap, 1), 'heard', false(cap, 1), ...
    'vx', zeros(cap, 1), 'vy', zeros(cap, 1), 'gone', false(cap, 1), 'uid', zeros(cap, 1), ...
    'target', zeros(cap, 1), 'threshold', zeros(cap, 1), 'spawnX', zeros(cap, 1), 'spawnY', zeros(cap, 1));
for k = tKeep'
    j = find(sprTypes == thType(k), 1);
    if isempty(j), continue; end
    stem = sprLumps{j};
    sid = sprId(stem(1:4));
    fr = stem(5) - 'A' + 1;
    if ~any(L.sprTex(sid, fr, :)), continue; end
    n = n + 1;
    T.x(n) = thX(k); T.y(n) = thY(k); T.ang(n) = deg2rad(thAng(k));
    T.spawnX(n) = thX(k); T.spawnY(n) = thY(k);
    T.type(n) = thType(k); T.spr(n) = sid; T.fr(n) = fr;
    T.hang(n) = any(hanging == thType(k));
    T.uid(n) = n;
    T.ambush(n) = bitand(thFlags(k), 8) > 0;
    m = find(I.monTypes == thType(k), 1);
    if ~isempty(m)
        T.mon(n) = m; T.hp(n) = I.mon(m).hp; T.r(n) = I.mon(m).r; T.h(n) = I.mon(m).h;
        T.solid(n) = true;
        T.fuzz(n) = thType(k) == I.spectreType;
        if I.mon(m).speed > 0
            T.st(n) = 1;
            T.tic(n) = 1 + floor(rand * 10);        % spread out the wake-up checks
        end
    end
    q = find(I.itemTypes == thType(k), 1);
    if ~isempty(q), T.item(n) = q; end
    d = find(I.solid(:, 1) == thType(k), 1);
    if ~isempty(d)
        T.solid(n) = true; T.r(n) = I.solid(d, 2); T.h(n) = 56;
    end
end
fn = fieldnames(T);
for k = 1:numel(fn)
    T.(fn{k}) = T.(fn{k})(1:n);
end
L.nextUid = n + 1;
L.things = T;
L.missiles = struct('x', zeros(0, 1), 'y', zeros(0, 1), 'z', zeros(0, 1), 'vx', zeros(0, 1), ...
    'vy', zeros(0, 1), 'vz', zeros(0, 1), 'ang', zeros(0, 1), 'owner', zeros(0, 1), ...
    'kind', zeros(0, 1), 'spr', zeros(0, 1), 'fr', zeros(0, 1), 'st', zeros(0, 1), ...
    'tic', zeros(0, 1), 'idx', zeros(0, 1), 'sec', zeros(0, 1));
L.sprId = sprId;

% Sector pairs that can never see each other, precomputed in the map.
L.reject = false(nSec, nSec);
if strcmp(names{mi + 9}, 'REJECT')
    rejBytes = lump(mi + 9);
    nb = ceil(nSec^2 / 8);
    if numel(rejBytes) >= nb
        bits = bitget(repmat(rejBytes(1:nb)', 8, 1), repmat((1:8)', 1, nb));
        L.reject = reshape(logical(bits(1 : nSec^2)), nSec, nSec)';
    end
end

%% ---- Build the atlas ----
sizes = cellfun(@numel, imgs);
L.texOff = [0; cumsum(sizes(1:end-1))];
L.atlas = zeros(sum(sizes), 1, 'uint8');
L.atlasMask = false(sum(sizes), 1);
for k = 1:numel(imgs)
    L.atlas(L.texOff(k) + 1 : L.texOff(k) + sizes(k)) = imgs{k}(:);
    L.atlasMask(L.texOff(k) + 1 : L.texOff(k) + sizes(k)) = masks{k}(:);
end
L.skyTex = find(strcmp(usedTex, skyName), 1);
L.texFrame = (1:numel(imgs))';              % which picture shows in place of each texture
L.texAnim = cellfun(@(seq) texIds(seq, usedTex), texSeqs, 'UniformOutput', false);
L.texSwap = zeros(numel(imgs), 1);          % switch texture id -> its other state
for k = find(startsWith(usedTex, 'SW1') | startsWith(usedTex, 'SW2'))'
    other = find(strcmp(usedTex, switchPartner(usedTex{k})), 1);
    if ~isempty(other), L.texSwap(k) = other; end
end

%% ---- Per-seg table ----
upperId = texIds(upperN, usedTex);
lowerId = texIds(lowerN, usedTex);
midId   = texIds(midN, usedTex);
nSeg = numel(sgV1);
frontSide = zeros(nSeg, 1); backSide = zeros(nSeg, 1);
for k = 1:nSeg
    a = sgSideIdx(k) + 1;
    frontSide(k) = lnSide(sgLine(k), a);
    backSide(k)  = lnSide(sgLine(k), 3 - a);
end
fs = frontSide + 1;
hasBack = backSide ~= 65535;

L.sgV1 = sgV1; L.sgV2 = sgV2; L.sgLine = sgLine;
L.sgFront = sideSec(fs);
L.sgBack = zeros(nSeg, 1);
L.sgBack(hasBack) = sideSec(backSide(hasBack) + 1);
L.sgUpper = upperId(fs); L.sgLower = lowerId(fs); L.sgMid = midId(fs);
L.sgU0 = sgOff + sideX(fs);
L.sgLen = hypot(L.vx(sgV2) - L.vx(sgV1), L.vy(sgV2) - L.vy(sgV1));
L.sgRowOff = sideY(fs);
fl = lnFlags(sgLine);
L.sgPegTop = bitand(fl, 8) > 0;
L.sgPegBot = bitand(fl, 16) > 0;
% Doom's fake contrast: east-west walls one step darker, north-south one lighter.
L.sgContrast = zeros(nSeg, 1);
L.sgContrast(L.vy(sgV1) == L.vy(sgV2)) = -1;
L.sgContrast(L.vx(sgV1) == L.vx(sgV2)) = 1;

%% ---- Line table for collision ----
rs = lnSide(:, 1); ls = lnSide(:, 2);
oneSided = ls == 65535;
L.lnX1 = L.vx(lnV1); L.lnY1 = L.vy(lnV1);
L.lnDX = L.vx(lnV2) - L.lnX1; L.lnDY = L.vy(lnV2) - L.lnY1;
L.lnLen2 = max(L.lnDX.^2 + L.lnDY.^2, 1);
L.lnBlock = oneSided | bitand(lnFlags, 1) > 0;
L.lnSecA = sideSec(rs + 1);                 % front (right) sector
L.lnSecB = zeros(numel(rs), 1);             % back (left) sector, 0 if none
L.lnSecB(~oneSided) = sideSec(ls(~oneSided) + 1);
L = wd_linegeom(L);

% Sector of each subsector (from its first seg), used for point queries.
L.ssSector = L.sgFront(L.ssFirst);
for k = 1:numel(L.things.x)
    L.things.sec(k) = wd_sector(L, L.things.x(k), L.things.y(k));
    if L.things.mon(k) > 0 && I.mon(L.things.mon(k)).fly
        L.things.z(k) = L.secFloor(L.things.sec(k));
    end
end
L.teleSec = zeros(numel(L.teleX), 1);
for k = 1:numel(L.teleX)
    L.teleSec(k) = wd_sector(L, L.teleX(k), L.teleY(k));
end
L.lnSpecial(L.lnSpecial >= numel(I.lines)) = 0;     % types from later ports
L.lnFlags = lnFlags;
L.lnSoundBlock = bitand(lnFlags, 64) > 0;
L.lnMonBlock = bitand(lnFlags, 2) > 0;
L.lnSecret = bitand(lnFlags, 32) > 0;
L.mapName = mapName;
L.nSectors = nSec;
L.missingTextures = sum(missing);
L.lnSeen = false(numel(rs), 1);             % lines shown on the automap
L.scrollSegs = find(L.lnSpecial(sgLine) == I.scrollSpecial & sgSideIdx == 0);
L.totals = [sum(L.things.mon > 0 & L.things.type ~= I.barrelType & L.things.type ~= I.lostSoulType), ...
    sum(ismember(L.things.type, I.countItemTypes)), sum(L.secSpecial == I.secretSpecial)];
L = wd_anim('init', L);
end

%% ===================== local helpers =====================
function v = i16(r, o)
v = double(typecast(reshape(r(o+1:o+2, :), [], 1), 'int16'));
end

function v = u16(r, o)
v = double(typecast(reshape(r(o+1:o+2, :), [], 1), 'uint16'));
end

function s = cleanName(bytes)
bytes = bytes(:)';
z = find(bytes == 0, 1);
if ~isempty(z), bytes = bytes(1:z-1); end
s = upper(char(bytes));
end

function c = fixedNames(r, o)
n = size(r, 2);
c = cell(n, 1);
for k = 1:n
    c{k} = cleanName(r(o+1:o+8, k));
end
end

function c = childCode(v)
%CHILDCODE  Positive = node index, negative = -(subsector index).
c = v + 1;
leaf = v >= 32768;
c(leaf) = -(v(leaf) - 32768 + 1);
end

function [tex, flip] = setRot(tex, flip, sid, frChar, rotChar, tid, mirrored)
fr = frChar - 'A' + 1;
if fr < 1 || fr > 26, return; end
rot = rotChar - '0';
if rot == 0
    tex(sid, fr, :) = tid;
    flip(sid, fr, :) = mirrored;
elseif rot >= 1 && rot <= 8
    tex(sid, fr, rot) = tid;
    flip(sid, fr, rot) = mirrored;
end
end

function c = picStruct(d)
[img, mask, lo, to] = wd_decodepatch(d);
c = struct('img', img, 'mask', mask, 'lo', lo, 'to', to);
end

function n = switchPartner(n)
if n(3) == '1', n(3) = '2'; else, n(3) = '1'; end
end

function ids = flatIds(names, list)
[~, ids] = ismember(names, list);
end

function ids = texIds(names, list)
[~, ids] = ismember(names, list);
end

function [img, mask] = composeTexture(def, patchNames, idx, lump, cache)
%COMPOSETEXTURE  Paint a TEXTUREx entry's patches onto one canvas.
d = def{1}; o = def{2};
w = double(typecast(d(o + (13:14)), 'int16'));
h = double(typecast(d(o + (15:16)), 'int16'));
n = double(typecast(d(o + (21:22)), 'int16'));
img = zeros(h, w, 'uint8');
mask = false(h, w);
for k = 1:n
    q = o + 22 + (k - 1) * 10;
    ox = double(typecast(d(q + (1:2)), 'int16'));
    oy = double(typecast(d(q + (3:4)), 'int16'));
    pi = double(typecast(d(q + (5:6)), 'int16')) + 1;
    nm = patchNames{pi};
    if ~isKey(cache, nm)
        if ~isKey(idx, nm), continue; end
        [pImg, pMask] = wd_decodepatch(lump(idx(nm)));
        cache(nm) = {pImg, pMask};
    end
    entry = cache(nm);
    pImg = entry{1}; pMask = entry{2};
    [ph, pw] = size(pImg);
    r1 = max(1, oy + 1); r2 = min(h, oy + ph);
    c1 = max(1, ox + 1); c2 = min(w, ox + pw);
    if r1 > r2 || c1 > c2, continue; end
    subImg  = pImg((r1:r2) - oy, (c1:c2) - ox);
    subMask = pMask((r1:r2) - oy, (c1:c2) - ox);
    canvas = img(r1:r2, c1:c2);
    canvas(subMask) = subImg(subMask);
    img(r1:r2, c1:c2) = canvas;
    mask(r1:r2, c1:c2) = mask(r1:r2, c1:c2) | subMask;
end
end

function [types, lumps, hanging] = spriteTable()
%SPRITETABLE  Thing type number -> sprite lump stem (name + frame letter).
t = {3004 'POSSA'; 9 'SPOSA'; 3001 'TROOA'; 3002 'SARGA'; 58 'SARGA'; 3006 'SKULA'
     3005 'HEADA'; 3003 'BOSSA'; 16 'CYBRA'; 7 'SPIDA'; 65 'CPOSA'; 64 'VILEA'
     66 'SKELA'; 67 'FATTA'; 68 'BSPIA'; 69 'BOS2A'; 71 'PAINA'; 84 'SSWVA'
     2011 'STIMA'; 2012 'MEDIA'; 2013 'SOULA'; 2014 'BON1A'; 2015 'BON2A'
     2018 'ARM1A'; 2019 'ARM2A'; 2022 'PINVA'; 2023 'PSTRA'; 2024 'PINSA'
     2025 'SUITA'; 2026 'PMAPA'; 2045 'PVISA'; 83 'MEGAA'; 8 'BPAKA'
     5 'BKEYA'; 6 'YKEYA'; 13 'RKEYA'; 38 'RSKUA'; 39 'YSKUA'; 40 'BSKUA'
     2007 'CLIPA'; 2008 'SHELA'; 2010 'ROCKA'; 2047 'CELLA'; 2046 'BROKA'
     2048 'AMMOA'; 2049 'SBOXA'; 17 'CELPA'; 2001 'SHOTA'; 82 'SGN2A'
     2002 'MGUNA'; 2003 'LAUNA'; 2004 'PLASA'; 2005 'CSAWA'; 2006 'BFUGA'
     2035 'BAR1A'; 2028 'COLUA'; 30 'COL1A'; 31 'COL2A'; 32 'COL3A'; 33 'COL4A'
     36 'COL5A'; 37 'COL6A'; 41 'CEYEA'; 42 'FSKUA'; 43 'TRE1A'; 44 'TBLUA'
     45 'TGRNA'; 46 'TREDA'; 47 'SMITA'; 48 'ELECA'; 54 'TRE2A'; 55 'SMBTA'
     56 'SMGTA'; 57 'SMRTA'; 70 'FCANA'; 85 'TLMPA'; 86 'TLP2A'; 34 'CANDA'
     35 'CBRAA'; 10 'PLAYW'; 12 'PLAYW'; 15 'PLAYN'; 18 'POSSL'; 19 'SPOSL'
     20 'TROOM'; 21 'SARGN'; 22 'HEADL'; 23 'SKULK'; 24 'POL5A'; 25 'POL1A'
     26 'POL6A'; 27 'POL4A'; 28 'POL2A'; 29 'POL3A'; 49 'GOR1A'; 50 'GOR2A'
     51 'GOR3A'; 52 'GOR4A'; 53 'GOR5A'; 59 'GOR2A'; 60 'GOR4A'; 61 'GOR3A'
     62 'GOR5A'; 63 'GOR1A'; 72 'KEENA'; 73 'HDB1A'; 74 'HDB2A'; 75 'HDB3A'
     76 'HDB4A'; 77 'HDB5A'; 78 'HDB6A'; 79 'POB1A'; 80 'POB2A'; 81 'BRS1A'};
types = cell2mat(t(:, 1));
lumps = t(:, 2);
hanging = [49:53, 59:63, 73:78];
end
