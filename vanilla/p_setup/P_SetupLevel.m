function P_SetupLevel(d, episode, map, playermask, skill) %#ok<INUSD>
%P_SETUPLEVEL  Load a map from the WAD and set up the world, in Doom's order.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.totalkills = 0;
d.totalitems = 0;
d.totalsecret = 0;
d.pl_killcount(:) = 0;
d.pl_secretcount(:) = 0;
d.pl_itemcount(:) = 0;

% Initial height of the view, set properly by the player's first think.
d.pl_viewz(d.consoleplayer) = 1;

% Make sure all sounds are stopped before the level's memory is freed.
S_Start(d);

P_InitThinkers(d);

if strcmp(d.gamemode, 'commercial')
    lumpname = sprintf('MAP%02d', map);
else
    lumpname = sprintf('E%dM%d', episode, map);
end
lumpnum = W_GetNumForName(d, lumpname);

d.leveltime = 0;

% Most of this ordering is important. Offsets are those of the map lumps.
P_LoadBlockMap(d, lumpnum + 10);
P_LoadVertexes(d, lumpnum + 4);
P_LoadSectors(d, lumpnum + 8);
P_LoadSideDefs(d, lumpnum + 3);
P_LoadLineDefs(d, lumpnum + 2);
P_LoadSubsectors(d, lumpnum + 6);
P_LoadNodes(d, lumpnum + 7);
P_LoadSegs(d, lumpnum + 5);
d.rejectmatrix = W_CacheLumpNum(d, lumpnum + 9);
P_GroupLines(d);

d.bodyqueslot = 0;
d.deathmatch_p = 0;
P_LoadThings(d, lumpnum + 1);

% In deathmatch the active players spawn at random.
if d.deathmatch
    for i = 1:4
        if d.playeringame(i)
            d.pl_mo(i) = 0;
            G_DeathMatchSpawnPlayer(d, i);
        end
    end
end

d.iquehead = 0;
d.iquetail = 0;

P_SpawnSpecials(d);
end

%% ======================= readers =======================
function v = i16(r, o)
v = double(typecast(reshape(r(o + 1 : o + 2, :), [], 1), 'int16'));
end

function v = u16(r, o)
v = double(typecast(reshape(r(o + 1 : o + 2, :), [], 1), 'uint16'));
end

function names = name8(r, o)
n = size(r, 2);
names = cell(n, 1);
for k = 1:n
    raw = r(o + 1 : o + 8, k)';
    z = find(raw == 0, 1);
    if ~isempty(z), raw = raw(1:z - 1); end
    names{k} = upper(char(raw));
end
end

function r = records(d, lump, size_)
r = reshape(W_CacheLumpNum(d, lump), size_, []);
end

%% ======================= P_Load* =======================
function P_LoadVertexes(d, lump)
r = records(d, lump, 4);
d.numvertexes = size(r, 2);
d.vx = i16(r, 0) * 65536;
d.vy = i16(r, 2) * 65536;
end

function P_LoadSectors(d, lump)
r = records(d, lump, 26);
n = size(r, 2);
d.numsectors = n;
d.sec_floorheight = i16(r, 0) * 65536;
d.sec_ceilingheight = i16(r, 2) * 65536;
floorNames = name8(r, 4);
ceilNames = name8(r, 12);
d.sec_floorpic = zeros(n, 1);
d.sec_ceilingpic = zeros(n, 1);
for k = 1:n
    d.sec_floorpic(k) = R_FlatNumForName(d, floorNames{k});
    d.sec_ceilingpic(k) = R_FlatNumForName(d, ceilNames{k});
end
d.sec_lightlevel = i16(r, 20);
d.sec_special = i16(r, 22);
d.sec_tag = i16(r, 24);
d.sec_thinglist = zeros(n, 1);
d.sec_soundtraversed = zeros(n, 1);
d.sec_soundtarget = zeros(n, 1);
d.sec_blockbox = zeros(n, 4);
d.sec_soundorg_x = zeros(n, 1);
d.sec_soundorg_y = zeros(n, 1);
d.sec_validcount = zeros(n, 1);
d.sec_specialdata = zeros(n, 1);
d.sec_linecount = zeros(n, 1);
d.sec_linestart = zeros(n, 1);
end

function P_LoadSideDefs(d, lump)
r = records(d, lump, 30);
n = size(r, 2);
d.numsides = n;
d.sd_textureoffset = i16(r, 0) * 65536;
d.sd_rowoffset = i16(r, 2) * 65536;
top = name8(r, 4);
bottom = name8(r, 12);
mid = name8(r, 20);
d.sd_toptexture = zeros(n, 1);
d.sd_bottomtexture = zeros(n, 1);
d.sd_midtexture = zeros(n, 1);
for k = 1:n
    d.sd_toptexture(k) = R_TextureNumForName(d, top{k});
    d.sd_bottomtexture(k) = R_TextureNumForName(d, bottom{k});
    d.sd_midtexture(k) = R_TextureNumForName(d, mid{k});
end
d.sd_sector = i16(r, 28) + 1;
end

function P_LoadLineDefs(d, lump)
r = records(d, lump, 14);
n = size(r, 2);
d.numlines = n;
d.ln_flags = u16(r, 4);
d.ln_special = i16(r, 6);
d.ln_tag = i16(r, 8);
d.ln_v1 = u16(r, 0) + 1;
d.ln_v2 = u16(r, 2) + 1;
x1 = d.vx(d.ln_v1); y1 = d.vy(d.ln_v1);
x2 = d.vx(d.ln_v2); y2 = d.vy(d.ln_v2);
d.ln_dx = mod(x2 - x1 + 2147483648, 4294967296) - 2147483648;
d.ln_dy = mod(y2 - y1 + 2147483648, 4294967296) - 2147483648;
d.ln_slopetype = zeros(n, 1);
for k = 1:n
    if d.ln_dx(k) == 0
        d.ln_slopetype(k) = d.E.ST_VERTICAL;
    elseif d.ln_dy(k) == 0
        d.ln_slopetype(k) = d.E.ST_HORIZONTAL;
    elseif FixedDiv(d.ln_dy(k), d.ln_dx(k)) > 0
        d.ln_slopetype(k) = d.E.ST_POSITIVE;
    else
        d.ln_slopetype(k) = d.E.ST_NEGATIVE;
    end
end
% [top bottom left right]
d.ln_bbox = [max(y1, y2), min(y1, y2), min(x1, x2), max(x1, x2)];
% A side number of 0 means there is no side.
d.ln_sidenum = [i16(r, 10) + 1, i16(r, 12) + 1];
d.ln_frontsector = zeros(n, 1);
d.ln_backsector = zeros(n, 1);
has = d.ln_sidenum(:, 1) > 0;
d.ln_frontsector(has) = d.sd_sector(d.ln_sidenum(has, 1));
has = d.ln_sidenum(:, 2) > 0;
d.ln_backsector(has) = d.sd_sector(d.ln_sidenum(has, 2));
d.ln_validcount = zeros(n, 1);
end

function P_LoadSubsectors(d, lump)
r = records(d, lump, 4);
d.numsubsectors = size(r, 2);
d.ss_numlines = i16(r, 0);
d.ss_firstline = i16(r, 2) + 1;
d.ss_sector = zeros(d.numsubsectors, 1);
end

function P_LoadNodes(d, lump)
r = records(d, lump, 28);
n = size(r, 2);
d.numnodes = n;
d.nd_x = i16(r, 0) * 65536;
d.nd_y = i16(r, 2) * 65536;
d.nd_dx = i16(r, 4) * 65536;
d.nd_dy = i16(r, 6) * 65536;
% nd_bbox(node, child, k), child 1 or 2 and k in the order [top bottom left right].
d.nd_bbox = zeros(n, 2, 4);
for k = 1:4
    d.nd_bbox(:, 1, k) = i16(r, 8 + (k - 1) * 2) * 65536;
    d.nd_bbox(:, 2, k) = i16(r, 16 + (k - 1) * 2) * 65536;
end
% Raw numbers, as in C: 0-based, with the top bit marking a subsector.
d.nd_children = [u16(r, 24), u16(r, 26)];
end

function P_LoadSegs(d, lump)
r = records(d, lump, 12);
n = size(r, 2);
d.numsegs = n;
d.seg_v1 = i16(r, 0) + 1;
d.seg_v2 = i16(r, 2) + 1;
d.seg_angle = mod(i16(r, 4) * 65536, 4294967296);
d.seg_linedef = i16(r, 6) + 1;
side = i16(r, 8);
d.seg_offset = i16(r, 10) * 65536;
d.seg_sidedef = zeros(n, 1);
d.seg_frontsector = zeros(n, 1);
d.seg_backsector = zeros(n, 1);
for k = 1:n
    ld = d.seg_linedef(k);
    sd = d.ln_sidenum(ld, side(k) + 1);
    d.seg_sidedef(k) = sd;
    d.seg_frontsector(k) = d.sd_sector(sd);
    if bitand(d.ln_flags(ld), d.E.ML_TWOSIDED)
        d.seg_backsector(k) = d.sd_sector(d.ln_sidenum(ld, 2 - side(k)));
    end
end
end

function P_LoadBlockMap(d, lump)
b = W_CacheLumpNum(d, lump);
% blockmaplump(1) is blockmaplump[0] in C. The block offsets start at element 5.
d.blockmaplump = double(typecast(b, 'int16'));
d.bmaporgx = d.blockmaplump(1) * 65536;
d.bmaporgy = d.blockmaplump(2) * 65536;
d.bmapwidth = d.blockmaplump(3);
d.bmapheight = d.blockmaplump(4);
d.blocklinks = zeros(d.bmapwidth * d.bmapheight, 1);
end

function P_GroupLines(d)
d.ss_sector = d.sd_sector(d.seg_sidedef(d.ss_firstline));

% The lines of each sector, in line order. A line with the same sector on both sides
% is listed once.
lists = cell(d.numsectors, 1);
for j = 1:d.numlines
    f = d.ln_frontsector(j);
    lists{f}(end + 1) = j;
    b = d.ln_backsector(j);
    if b > 0 && b ~= f
        lists{b}(end + 1) = j;
    end
end
all = zeros(sum(cellfun(@numel, lists)), 1);
at = 0;
for s = 1:d.numsectors
    list = lists{s};
    d.sec_linestart(s) = at + 1;
    d.sec_linecount(s) = numel(list);
    all(at + 1 : at + numel(list)) = list;
    at = at + numel(list);

    box = M_ClearBox();
    for j = list
        box = M_AddToBox(box, d.vx(d.ln_v1(j)), d.vy(d.ln_v1(j)));
        box = M_AddToBox(box, d.vx(d.ln_v2(j)), d.vy(d.ln_v2(j)));
    end
    d.sec_soundorg_x(s) = fix(wrap32(box(4) + box(3)) / 2);
    d.sec_soundorg_y(s) = fix(wrap32(box(1) + box(2)) / 2);

    % Adjust the bounding box to map blocks. Order is [top bottom left right].
    block = floor(wrap32(box(1) - d.bmaporgy + 2097152) / 8388608);
    if block >= d.bmapheight, block = d.bmapheight - 1; end
    d.sec_blockbox(s, 1) = block;
    block = floor(wrap32(box(2) - d.bmaporgy - 2097152) / 8388608);
    if block < 0, block = 0; end
    d.sec_blockbox(s, 2) = block;
    block = floor(wrap32(box(4) - d.bmaporgx + 2097152) / 8388608);
    if block >= d.bmapwidth, block = d.bmapwidth - 1; end
    d.sec_blockbox(s, 4) = block;
    block = floor(wrap32(box(3) - d.bmaporgx - 2097152) / 8388608);
    if block < 0, block = 0; end
    d.sec_blockbox(s, 3) = block;
end
d.sec_linelist = all;
end

function P_LoadThings(d, lump)
r = records(d, lump, 10);
x = i16(r, 0); y = i16(r, 2); angle = i16(r, 4); type = i16(r, 6); options = i16(r, 8);
notInDoom1 = [68 64 88 89 69 67 71 65 66 84];
for k = 1:size(r, 2)
    % Do not spawn the Doom 2 monsters unless this is Doom 2. As in C, this stops loading.
    if ~strcmp(d.gamemode, 'commercial') && any(type(k) == notInDoom1)
        break;
    end
    P_SpawnMapThing(d, x(k), y(k), angle(k), type(k), options(k));
end
end
