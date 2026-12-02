function R_InitData(d)
%R_INITDATA  Locates all the lumps used by all views: textures, flats, sprites, colormaps.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

R_InitTextures(d);
R_InitFlats(d);
R_InitSpriteLumps(d);
R_InitColormaps(d);
end

function R_InitTextures(d)
% Load the patch names from PNAMES.
b = d.wad_bytes;
n = W_GetNumForName(d, 'PNAMES');
p = d.lump_pos(n);
nummappatches = double(typecast(b(p + 1 : p + 4), 'int32'));
patchlookup = zeros(nummappatches, 1);
for i = 1:nummappatches
    raw = b(p + 4 + (i - 1) * 8 + (1:8))';
    z = find(raw == 0, 1);
    if ~isempty(z), raw = raw(1:z - 1); end
    patchlookup(i) = W_CheckNumForName(d, char(raw));
end

% Load the map texture definitions from TEXTURE1 and TEXTURE2.
names = {};
widths = [];
heights = [];
masks = [];
textures = struct('patches', {});
for lumpName = {'TEXTURE1', 'TEXTURE2'}
    n = W_CheckNumForName(d, lumpName{1});
    if n < 0, continue; end
    p = d.lump_pos(n);
    maxoff = d.lump_size(n);
    count = double(typecast(b(p + 1 : p + 4), 'int32'));
    offs = double(typecast(b(p + 5 : p + 4 + 4 * count), 'int32'));
    for k = 1:count
        o = offs(k);
        if o > maxoff
            error('doom:R_InitTextures', 'R_InitTextures: bad texture directory');
        end
        q = p + o;
        raw = b(q + (1:8))';
        z = find(raw == 0, 1);
        if ~isempty(z), raw = raw(1:z - 1); end
        name = upper(char(raw));
        width = double(typecast(b(q + (13:14)), 'int16'));
        height = double(typecast(b(q + (15:16)), 'int16'));
        patchcount = double(typecast(b(q + (21:22)), 'int16'));
        % mappatch_t: originx originy patch stepdir colormap, 5 shorts each.
        mp = reshape(double(typecast(b(q + 22 + (1 : 10 * patchcount)), 'int16')), 5, patchcount);
        patches = [mp(1, :)', mp(2, :)', patchlookup(mp(3, :) + 1)];
        if any(patches(:, 3) == -1)
            error('doom:R_InitTextures', 'R_InitTextures: Missing patch in texture %s', name);
        end
        j = 1;
        while j * 2 <= width
            j = j * 2;
        end
        names{end + 1, 1} = name; %#ok<AGROW>
        widths(end + 1, 1) = width; %#ok<AGROW>
        heights(end + 1, 1) = height; %#ok<AGROW>
        masks(end + 1, 1) = j - 1; %#ok<AGROW>
        textures(end + 1, 1).patches = patches; %#ok<AGROW>
    end
end
assert(~isempty(names), 'R_InitData:textures', 'The WAD has no textures.');
nt = numel(names);
d.numtextures = nt;
d.texture_names = names;
d.texture_width = widths;
d.textureheight = heights * 65536;          % fixed point, as in Doom
d.texturewidthmask = masks;
d.textures = textures;
% The first texture of a name is the one Doom finds.
d.texture_index = containers.Map('KeyType', 'char', 'ValueType', 'double');
for k = nt:-1:1
    d.texture_index(names{k}) = k - 1;
end

% Precalculate whatever possible.
d.texturecolumnlump = cell(nt, 1);
d.texturecolumnofs = cell(nt, 1);
d.texturecompositesize = zeros(nt, 1);
for i = 1:nt
    R_GenerateLookup(d, i);
end

% The bytes every source points into: the WAD, then the composite textures, then the patches
% of the textures. A column can read 127 bytes on, past the end of its block. In C that is
% zone memory, which cannot be known here, so each block is followed by 128 zero bytes.
d.texturecomposite = zeros(nt, 1);
total = numel(b);
for i = 1:nt
    d.texturecomposite(i) = total;
    if d.texturecompositesize(i) > 0
        total = total + d.texturecompositesize(i) + 128;
    end
end
used = unique(vertcat(textures.patches), 'rows');
used = unique(used(:, 3));
patchpos = zeros(numel(d.lump_pos), 1);
patchpos(used) = total + [0; cumsum(d.lump_size(used(1:end - 1)) + 128)];
pool = zeros(total + sum(d.lump_size(used)) + 128 * numel(used), 1, 'uint8');
pool(1:numel(b)) = b;
for lump = used'
    pool(patchpos(lump) + (1:d.lump_size(lump))) = b(d.lump_pos(lump) + (1:d.lump_size(lump)));
end
if d.track_ub
    % For vd_framecompare: which bytes those are.
    pad = false(numel(pool), 1);
    for i = find(d.texturecompositesize > 0)'
        pad(d.texturecomposite(i) + d.texturecompositesize(i) + (1:128)) = true;
    end
    for lump = used'
        pad(patchpos(lump) + d.lump_size(lump) + (1:128)) = true;
    end
    d.rpool_pad = pad;
end
d.rpool = pool;
d.texturecolpos = cell(nt, 1);
for i = 1:nt
    if d.texturecompositesize(i) > 0
        R_GenerateComposite(d, i);
    end
    lump = d.texturecolumnlump{i};
    ofs = d.texturecolumnofs{i};
    pos = d.texturecomposite(i) + ofs;      % as R_GetColumn: its lump, or the composite
    single = lump > 1;                      % lump numbers start at 1 here
    pos(single) = patchpos(lump(single)) + ofs(single);
    d.texturecolpos{i} = pos;
end

% Create translation table for global animation.
d.texturetranslation = (0:nt)';
end

function R_GenerateLookup(d, i)
% Count the columns covered by more than one patch, and fill in the lump and offset, so
% columns with only a single patch are all done.
width = d.texture_width(i);
height = d.textureheight(i) / 65536;
patches = d.textures(i).patches;
patchcount = zeros(width, 1);
collump = zeros(width, 1);
colofs = zeros(width, 1);
b = d.wad_bytes;
for k = 1:size(patches, 1)
    lump = patches(k, 3);
    p = d.lump_pos(lump);
    pw = double(typecast(b(p + 1 : p + 2), 'int16'));
    ofs = double(typecast(b(p + 9 : p + 8 + 4 * pw), 'int32'));
    x1 = patches(k, 1);
    x2 = x1 + pw;
    if x1 < 0
        x = 0;
    else
        x = x1;
    end
    if x2 > width
        x2 = width;
    end
    if x < x2
        cols = (x:x2 - 1)';
        patchcount(cols + 1) = patchcount(cols + 1) + 1;
        collump(cols + 1) = lump;
        colofs(cols + 1) = mod(ofs(cols - x1 + 1) + 3, 65536);
    end
end
size_ = 0;
for x = 1:width
    if patchcount(x) == 0
        % As C, this leaves the remaining columns as they are.
        fprintf('R_GenerateLookup: column without a patch (%s)\n', d.texture_names{i});
        break;
    end
    if patchcount(x) > 1
        % Use the cached block.
        collump(x) = -1;
        colofs(x) = size_;
        if size_ > 65536 - height
            error('doom:R_GenerateLookup', 'R_GenerateLookup: texture %d is >64k', i - 1);
        end
        size_ = size_ + height;
    end
end
d.texturecolumnlump{i} = collump;
d.texturecolumnofs{i} = colofs;
d.texturecompositesize(i) = size_;
end

function R_GenerateComposite(d, i)
% The composite texture is created from the patches, and each column is cached.
width = d.texture_width(i);
height = d.textureheight(i) / 65536;
patches = d.textures(i).patches;
collump = d.texturecolumnlump{i};
colofs = d.texturecolumnofs{i};
b = d.wad_bytes;
block = d.texturecomposite(i);
pool = d.rpool;
d.rpool = [];
for k = 1:size(patches, 1)
    lump = patches(k, 3);
    p = d.lump_pos(lump);
    pw = double(typecast(b(p + 1 : p + 2), 'int16'));
    ofs = double(typecast(b(p + 9 : p + 8 + 4 * pw), 'int32'));
    x1 = patches(k, 1);
    x2 = x1 + pw;
    if x1 < 0
        x = 0;
    else
        x = x1;
    end
    if x2 > width
        x2 = width;
    end
    originy = patches(k, 2);
    while x < x2
        % Column does not have multiple patches?
        if collump(x + 1) < 0
            % R_DrawColumnInCache
            cache = block + colofs(x + 1);
            q = p + ofs(x - x1 + 1);
            while b(q + 1) ~= 255
                count = double(b(q + 2));
                len = count;
                source = q + 3;
                position = originy + double(b(q + 1));
                if position < 0
                    count = count + position;
                    position = 0;
                end
                if position + count > height
                    count = height - position;
                end
                if count > 0
                    pool(cache + position + (1:count)) = b(source + (1:count));
                end
                q = q + len + 4;
            end
        end
        x = x + 1;
    end
end
d.rpool = pool;
end

function R_InitFlats(d)
d.firstflat = W_GetNumForName(d, 'F_START') + 1;
d.lastflat = W_GetNumForName(d, 'F_END') - 1;
d.numflats = d.lastflat - d.firstflat + 1;
% Create translation table for global animation.
d.flattranslation = (0:d.numflats)';
end

function R_InitSpriteLumps(d)
% The width and offsets of all sprites, and where each column of each one starts.
d.firstspritelump = W_GetNumForName(d, 'S_START') + 1;
d.lastspritelump = W_GetNumForName(d, 'S_END') - 1;
n = d.lastspritelump - d.firstspritelump + 1;
d.numspritelumps = n;
d.spritewidth = zeros(n, 1);
d.spriteoffset = zeros(n, 1);
d.spritetopoffset = zeros(n, 1);
d.spritecolpos = cell(n, 1);
b = d.wad_bytes;
% A column's first pixel can read 127 bytes on, past the end of its lump. In C that is zone
% memory, nearly always zeros. So sprites sit in rpool each with 128 zero bytes after it.
pool = d.rpool;
at = numel(pool);
sizes = d.lump_size(d.firstspritelump : d.lastspritelump);
pool(at + sum(sizes) + 128 * n, 1) = 0;
if d.track_ub, d.rpool_pad(numel(pool), 1) = false; end
for i = 1:n
    p = d.lump_pos(d.firstspritelump + i - 1);
    head = double(typecast(b(p + 1 : p + 8), 'int16'));
    d.spritewidth(i) = head(1) * 65536;
    d.spriteoffset(i) = head(3) * 65536;
    d.spritetopoffset(i) = head(4) * 65536;
    if p + 8 + 4 * head(1) <= numel(b) && head(1) > 0
        d.spritecolpos{i} = at + double(typecast(b(p + 9 : p + 8 + 4 * head(1)), 'int32'));
    end
    pool(at + (1:sizes(i))) = b(p + (1:sizes(i)));
    if d.track_ub
        d.rpool_pad(at + sizes(i) + (1:128)) = true;
    end
    at = at + sizes(i) + 128;
end
d.rpool = pool;
end

function R_InitColormaps(d)
% colormaps(map * 256 + color + 1). A colormap "pointer" is the offset map * 256.
d.colormaps = W_CacheLumpName(d, 'COLORMAP');
end
