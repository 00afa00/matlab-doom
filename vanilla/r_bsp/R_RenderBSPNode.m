function R_RenderBSPNode(d, bspnum)
%R_RENDERBSPNODE  Renders all subsectors below a given node, traversing the tree recursively.
%   bspnum is C's number. A view of a map with no nodes is -1, meaning subsector 0.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if bspnum < 0
    R_Subsector(d, 0);
else
    renderNode(d, bspnum, d.viewx, d.viewy);
end
end

function renderNode(d, bspnum, viewx, viewy)
% Found a subsector?
if bspnum >= 32768
    R_Subsector(d, bspnum - 32768);
    return;
end
bsp = bspnum + 1;

% Decide which side the view point is on (R_PointOnSide).
ndx = d.nd_dx(bsp);
ndy = d.nd_dy(bsp);
if ndx == 0
    if viewx <= d.nd_x(bsp)
        side = double(ndy > 0);
    else
        side = double(ndy < 0);
    end
elseif ndy == 0
    if viewy <= d.nd_y(bsp)
        side = double(ndx < 0);
    else
        side = double(ndx > 0);
    end
else
    dx = viewx - d.nd_x(bsp);
    if dx >= 2147483648 || dx < -2147483648
        dx = mod(dx + 2147483648, 4294967296) - 2147483648;
    end
    dy = viewy - d.nd_y(bsp);
    if dy >= 2147483648 || dy < -2147483648
        dy = mod(dy + 2147483648, 4294967296) - 2147483648;
    end
    % Try to quickly decide by looking at sign bits.
    if xor(xor(xor(ndy < 0, ndx < 0), dx < 0), dy < 0)
        side = double(xor(ndy < 0, dx < 0));
    else
        left = FixedMul(floor(ndy / 65536), dx);
        right = FixedMul(dy, floor(ndx / 65536));
        if right < left
            side = 0;
        else
            side = 1;
        end
    end
end

% Recursively divide front space.
renderNode(d, d.nd_children(bsp, side + 1), viewx, viewy);

% Possibly divide back space. (nd_bbox is by child, 1 or 2.)
other = 2 - side;
if R_CheckBBox(d, bsp, other)
    renderNode(d, d.nd_children(bsp, other), viewx, viewy);
end
end

function R_Subsector(d, num)
% Determine floor/ceiling planes. Add sprites of things in sector. Draw line segments.
if num >= d.numsubsectors
    error('doom:R_Subsector', 'R_Subsector: ss %d with numss = %d', num, d.numsubsectors);
end
d.sscount = d.sscount + 1;
sub = num + 1;
frontsector = d.ss_sector(sub);
d.frontsector = frontsector;
count = d.ss_numlines(sub);
line = d.ss_firstline(sub);

floorheight = d.sec_floorheight(frontsector);
ceilingheight = d.sec_ceilingheight(frontsector);
lightlevel = d.sec_lightlevel(frontsector);
viewz = d.viewz;
if floorheight < viewz
    d.floorplane = R_FindPlane(d, floorheight, d.sec_floorpic(frontsector), lightlevel);
else
    d.floorplane = 0;
end

ceilingpic = d.sec_ceilingpic(frontsector);
if ceilingheight > viewz || ceilingpic == d.skyflatnum
    d.ceilingplane = R_FindPlane(d, ceilingheight, ceilingpic, lightlevel);
else
    d.ceilingplane = 0;
end

R_AddSprites(d, frontsector);

for k = 0 : count - 1
    R_AddLine(d, line + k);
end
end

function a = pointToAngle(x, y, viewx, viewy, t)
% R_PointToAngle, with its arguments here so nothing is read from d.
x = x - viewx;
if x >= 2147483648 || x < -2147483648
    x = mod(x + 2147483648, 4294967296) - 2147483648;
end
y = y - viewy;
if y >= 2147483648 || y < -2147483648
    y = mod(y + 2147483648, 4294967296) - 2147483648;
end
if x >= 0
    if y >= 0
        if x > y
            a = t(slopeDiv(y, x) + 1);                                  % octant 0
        else
            a = 1073741824 - 1 - t(slopeDiv(x, y) + 1);                 % octant 1
        end
    else
        y = -y;
        if x > y
            a = t(slopeDiv(y, x) + 1);                                  % octant 8
            if a > 0, a = 4294967296 - a; end
        else
            a = 3221225472 + t(slopeDiv(x, y) + 1);                     % octant 7
        end
    end
else
    x = -x;
    if y >= 0
        if x > y
            a = 2147483648 - 1 - t(slopeDiv(y, x) + 1);                 % octant 3
        else
            a = 1073741824 + t(slopeDiv(x, y) + 1);                     % octant 2
        end
    else
        y = -y;
        if x > y
            a = 2147483648 + t(slopeDiv(y, x) + 1);                     % octant 4
        else
            a = 3221225472 - 1 - t(slopeDiv(x, y) + 1);                 % octant 5
        end
    end
end
end

function r = slopeDiv(num, den)
if den < 512
    r = 2048;
    return;
end
q = num * 8;
if q >= 4294967296, q = mod(q, 4294967296); end
r = floor(q / floor(den / 256));
if r > 2048, r = 2048; end
end

function R_AddLine(d, line)
% Clips the given segment and adds any visible pieces to the line list.
d.curline = line;
v1 = d.seg_v1(line);
v2 = d.seg_v2(line);
viewx = d.viewx;
viewy = d.viewy;
t = d.tantoangle;

% OPTIMIZE: quickly reject orthogonal back sides.
x = d.vx(v1); y = d.vy(v1);
if x == viewx && y == viewy
    angle1 = 0;
else
    angle1 = pointToAngle(x, y, viewx, viewy, t);
end
x = d.vx(v2); y = d.vy(v2);
if x == viewx && y == viewy
    angle2 = 0;
else
    angle2 = pointToAngle(x, y, viewx, viewy, t);
end

% Clip to view edges.
span = angle1 - angle2;
if span < 0, span = span + 4294967296; end

% Back side? I.e. backface culling?
if span >= 2147483648
    return;
end

% Global angle needed by segcalc.
d.rw_angle1 = angle1;
viewangle = d.viewangle;
angle1 = angle1 - viewangle;
if angle1 < 0, angle1 = angle1 + 4294967296; end
angle2 = angle2 - viewangle;
if angle2 < 0, angle2 = angle2 + 4294967296; end

clipangle = d.clipangle;
clip2 = mod(2 * clipangle, 4294967296);
tspan = angle1 + clipangle;
if tspan >= 4294967296, tspan = tspan - 4294967296; end
if tspan > clip2
    tspan = tspan - clip2;

    % Totally off the left edge?
    if tspan >= span
        return;
    end

    angle1 = clipangle;
end
tspan = clipangle - angle2;
if tspan < 0, tspan = tspan + 4294967296; end
if tspan > clip2
    tspan = tspan - clip2;

    % Totally off the left edge?
    if tspan >= span
        return;
    end
    angle2 = 4294967296 - clipangle;
end

% The seg is in the view range, but not necessarily visible.
angle1 = angle1 + 1073741824;
if angle1 >= 4294967296, angle1 = angle1 - 4294967296; end
angle2 = angle2 + 1073741824;
if angle2 >= 4294967296, angle2 = angle2 - 4294967296; end
x1 = d.viewangletox(floor(angle1 / 524288) + 1);
x2 = d.viewangletox(floor(angle2 / 524288) + 1);

% Does not cross a pixel?
if x1 == x2
    return;
end

backsector = d.seg_backsector(line);
d.backsector = backsector;

% Single sided line?
if backsector == 0
    R_ClipSolidWallSegment(d, x1, x2 - 1);
    return;
end

frontsector = d.frontsector;
backceil = d.sec_ceilingheight(backsector);
backfloor = d.sec_floorheight(backsector);
frontceil = d.sec_ceilingheight(frontsector);
frontfloor = d.sec_floorheight(frontsector);

% Closed door.
if backceil <= frontfloor || backfloor >= frontceil
    R_ClipSolidWallSegment(d, x1, x2 - 1);
    return;
end

% Window.
if backceil ~= frontceil || backfloor ~= frontfloor
    R_ClipPassWallSegment(d, x1, x2 - 1);
    return;
end

% Reject empty lines used for triggers and special events: identical floor and ceiling on
% both sides, identical light levels on both sides, and no middle texture.
if d.sec_ceilingpic(backsector) == d.sec_ceilingpic(frontsector) ...
        && d.sec_floorpic(backsector) == d.sec_floorpic(frontsector) ...
        && d.sec_lightlevel(backsector) == d.sec_lightlevel(frontsector) ...
        && d.sd_midtexture(d.seg_sidedef(line)) == 0
    return;
end

R_ClipPassWallSegment(d, x1, x2 - 1);
end

function R_ClipSolidWallSegment(d, first, last)
% Handles solid walls, e.g. single sided LineDefs (middle texture) that entirely block the view.
sf = d.solid_first;
sl = d.solid_last;

% Find the first range that touches the range (adjacent pixels are touching).
start = 1;
while sl(start) < first - 1
    start = start + 1;
end

if first < sf(start)
    if last < sf(start) - 1
        % Post is entirely visible (above start), so insert a new clippost.
        R_StoreWallRange(d, first, last);
        next = d.newend + 1;
        d.newend = next;

        while next ~= start
            sf(next) = sf(next - 1);
            sl(next) = sl(next - 1);
            next = next - 1;
        end
        sf(next) = first;
        sl(next) = last;
        d.solid_first = sf;
        d.solid_last = sl;
        return;
    end

    % There is a fragment above *start.
    R_StoreWallRange(d, first, sf(start) - 1);
    % Now adjust the clip size.
    sf(start) = first;
end

% Bottom contained in start?
if last <= sl(start)
    d.solid_first = sf;
    d.solid_last = sl;
    return;
end

next = start;
contained = false;
while last >= sf(next + 1) - 1
    % There is a fragment between two posts.
    R_StoreWallRange(d, sl(next) + 1, sf(next + 1) - 1);
    next = next + 1;

    if last <= sl(next)
        % Bottom is contained in next. Adjust the clip size.
        sl(start) = sl(next);
        contained = true;
        break;
    end
end

if ~contained
    % There is a fragment after *next.
    R_StoreWallRange(d, sl(next) + 1, last);
    % Adjust the clip size.
    sl(start) = last;
end

% Remove start+1 to next from the clip list, because start now covers their area.
if next ~= start
    newend = d.newend;
    % while (next++ != newend) *++start = *next;  next and newend are one past the end
    % in C, which here means newend + 1. The last copy reads the slot past the list.
    while next ~= newend + 1
        next = next + 1;
        start = start + 1;
        sf(start) = sf(next);
        sl(start) = sl(next);
    end
    d.newend = start;
end
d.solid_first = sf;
d.solid_last = sl;
end

function R_ClipPassWallSegment(d, first, last)
% Clips the given range of columns, but does not include it in the clip list.
% Handles windows, e.g. LineDefs with upper and lower texture.
sf = d.solid_first;
sl = d.solid_last;

% Find the first range that touches the range (adjacent pixels are touching).
start = 1;
while sl(start) < first - 1
    start = start + 1;
end

if first < sf(start)
    if last < sf(start) - 1
        % Post is entirely visible (above start).
        R_StoreWallRange(d, first, last);
        return;
    end

    % There is a fragment above *start.
    R_StoreWallRange(d, first, sf(start) - 1);
end

% Bottom contained in start?
if last <= sl(start)
    return;
end

while last >= sf(start + 1) - 1
    % There is a fragment between two posts.
    R_StoreWallRange(d, sl(start) + 1, sf(start + 1) - 1);
    start = start + 1;

    if last <= sl(start)
        return;
    end
end

% There is a fragment after *next.
R_StoreWallRange(d, sl(start) + 1, last);
end

function visible = R_CheckBBox(d, bsp, child)
% Checks BSP node/subtree bounding box. True if some part of the bbox might be visible.
viewx = d.viewx;
viewy = d.viewy;
% k: top 1, bottom 2, left 3, right 4.
top = d.nd_bbox(bsp, child, 1);
bottom = d.nd_bbox(bsp, child, 2);
left = d.nd_bbox(bsp, child, 3);
right = d.nd_bbox(bsp, child, 4);

% Find the corners of the box that define the edges from current viewpoint.
if viewx <= left
    boxx = 0;
elseif viewx < right
    boxx = 1;
else
    boxx = 2;
end

if viewy >= top
    boxy = 0;
elseif viewy > bottom
    boxy = 1;
else
    boxy = 2;
end

% checkcoord[boxpos]: {3,0,2,1},{3,0,2,0},{3,1,2,0},{0},{2,0,2,1},{0,0,0,0},{3,1,3,0},{0},
% {2,0,3,1},{2,1,3,1},{2,1,3,0}, and {0} at 11. Coordinates are 0 top 1 bottom 2 left 3 right.
switch boxy * 4 + boxx
    case 0,  x1 = right; y1 = top;    x2 = left;  y2 = bottom;
    case 1,  x1 = right; y1 = top;    x2 = left;  y2 = top;
    case 2,  x1 = right; y1 = bottom; x2 = left;  y2 = top;
    case 4,  x1 = left;  y1 = top;    x2 = left;  y2 = bottom;
    case 5
        visible = true;
        return;
    case 6,  x1 = right; y1 = bottom; x2 = right; y2 = top;
    case 8,  x1 = left;  y1 = top;    x2 = right; y2 = bottom;
    case 9,  x1 = left;  y1 = bottom; x2 = right; y2 = bottom;
    case 10, x1 = left;  y1 = bottom; x2 = right; y2 = top;
end

% check clip list for an open space
t = d.tantoangle;
viewangle = d.viewangle;
if x1 == viewx && y1 == viewy
    angle1 = 0;
else
    angle1 = pointToAngle(x1, y1, viewx, viewy, t);
end
angle1 = angle1 - viewangle;
if angle1 < 0, angle1 = angle1 + 4294967296; end
if x2 == viewx && y2 == viewy
    angle2 = 0;
else
    angle2 = pointToAngle(x2, y2, viewx, viewy, t);
end
angle2 = angle2 - viewangle;
if angle2 < 0, angle2 = angle2 + 4294967296; end

span = angle1 - angle2;
if span < 0, span = span + 4294967296; end

% Sitting on a line?
if span >= 2147483648
    visible = true;
    return;
end

clipangle = d.clipangle;
clip2 = mod(2 * clipangle, 4294967296);
tspan = angle1 + clipangle;
if tspan >= 4294967296, tspan = tspan - 4294967296; end

if tspan > clip2
    tspan = tspan - clip2;

    % Totally off the left edge?
    if tspan >= span
        visible = false;
        return;
    end

    angle1 = clipangle;
end
tspan = clipangle - angle2;
if tspan < 0, tspan = tspan + 4294967296; end
if tspan > clip2
    tspan = tspan - clip2;

    % Totally off the left edge?
    if tspan >= span
        visible = false;
        return;
    end

    angle2 = 4294967296 - clipangle;
end

% Find the first clippost that touches the source post (adjacent pixels are touching).
angle1 = angle1 + 1073741824;
if angle1 >= 4294967296, angle1 = angle1 - 4294967296; end
angle2 = angle2 + 1073741824;
if angle2 >= 4294967296, angle2 = angle2 - 4294967296; end
sx1 = d.viewangletox(floor(angle1 / 524288) + 1);
sx2 = d.viewangletox(floor(angle2 / 524288) + 1);

% Does not cross a pixel.
if sx1 == sx2
    visible = false;
    return;
end
sx2 = sx2 - 1;

sl = d.solid_last;
start = 1;
while sl(start) < sx2
    start = start + 1;
end

% Does the clippost contain the new span?
visible = ~(sx1 >= d.solid_first(start) && sx2 <= sl(start));
end
