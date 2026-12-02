function P = W_CachePatch(d, patch)
%W_CACHEPATCH  A picture from the WAD, by lump name or lump number, decoded once.
%   The struct has width, height, leftoffset, topoffset as in patch_t, lump, and the opaque
%   pixels: x and y (0-based, relative to the picture's corner), v their bytes, in the order
%   the C loops write them, so a later post wins over an earlier one.
%   A struct passed in is returned as it is.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if isstruct(patch)
    P = patch;
    return;
end
if ischar(patch) || isstring(patch)
    lump = W_GetNumForName(d, char(patch));
else
    lump = patch;
end
P = d.patchcache{lump};
if ~isempty(P), return; end

pos = d.lump_pos(lump);
b = d.wad_bytes;
head = double(typecast(b(pos + 1 : pos + 8), 'int16'));
P = struct('width', head(1), 'height', head(2), 'leftoffset', head(3), 'topoffset', head(4), ...
    'lump', lump, 'x', [], 'y', [], 'v', uint8([]));
w = head(1);
ofs = double(typecast(b(pos + 9 : pos + 8 + 4 * w), 'int32'));
xs = cell(w, 1);
ys = cell(w, 1);
vs = cell(w, 1);
for col = 1:w
    p = pos + ofs(col);
    n = 0;
    y = zeros(0, 1);
    v = uint8(zeros(0, 1));
    while true
        top = double(b(p + 1));
        if top == 255, break; end
        len = double(b(p + 2));
        y = [y; top + (0 : len - 1)']; %#ok<AGROW>
        v = [v; b(p + 4 : p + 3 + len)]; %#ok<AGROW>
        n = n + len;
        p = p + len + 4;
    end
    xs{col} = repmat(col - 1, n, 1);
    ys{col} = y;
    vs{col} = v;
end
P.x = vertcat(xs{:});
P.y = vertcat(ys{:});
P.v = vertcat(vs{:});
if isempty(P.x)
    P.x = zeros(0, 1);
    P.y = zeros(0, 1);
    P.v = uint8(zeros(0, 1));
end
d.patchcache{lump} = P;
end
