function r = P_PathTraverse(d, x1, y1, x2, y2, flags, trav)
%P_PATHTRAVERSE  Traces a line from x1,y1 to x2,y2, calling trav(d, k) for each intercept.
%   Returns true if the traverser function returns true for all lines.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
FRACUNIT = 65536;
d.earlyout = bitand(flags, E.PT_EARLYOUT) ~= 0;

d.validcount = d.validcount + 1;
d.ic_count = 0;

if mod(wrap32(x1 - d.bmaporgx), 8388608) == 0
    x1 = wrap32(x1 + FRACUNIT);     % don't side exactly on a line
end
if mod(wrap32(y1 - d.bmaporgy), 8388608) == 0
    y1 = wrap32(y1 + FRACUNIT);     % don't side exactly on a line
end

d.trace_x = x1;
d.trace_y = y1;
d.trace_dx = wrap32(x2 - x1);
d.trace_dy = wrap32(y2 - y1);

x1 = wrap32(x1 - d.bmaporgx);
y1 = wrap32(y1 - d.bmaporgy);
xt1 = floor(x1 / 8388608);
yt1 = floor(y1 / 8388608);

x2 = wrap32(x2 - d.bmaporgx);
y2 = wrap32(y2 - d.bmaporgy);
xt2 = floor(x2 / 8388608);
yt2 = floor(y2 / 8388608);

if xt2 > xt1
    mapxstep = 1;
    partial = FRACUNIT - mod(floor(x1 / 128), 65536);
    ystep = FixedDiv(wrap32(y2 - y1), wrap32(abs(wrap32(x2 - x1))));
elseif xt2 < xt1
    mapxstep = -1;
    partial = mod(floor(x1 / 128), 65536);
    ystep = FixedDiv(wrap32(y2 - y1), wrap32(abs(wrap32(x2 - x1))));
else
    mapxstep = 0;
    partial = FRACUNIT;
    ystep = 256 * FRACUNIT;
end

yintercept = wrap32(floor(y1 / 128) + FixedMul(partial, ystep));

if yt2 > yt1
    mapystep = 1;
    partial = FRACUNIT - mod(floor(y1 / 128), 65536);
    xstep = FixedDiv(wrap32(x2 - x1), wrap32(abs(wrap32(y2 - y1))));
elseif yt2 < yt1
    mapystep = -1;
    partial = mod(floor(y1 / 128), 65536);
    xstep = FixedDiv(wrap32(x2 - x1), wrap32(abs(wrap32(y2 - y1))));
else
    mapystep = 0;
    partial = FRACUNIT;
    xstep = 256 * FRACUNIT;
end
xintercept = wrap32(floor(x1 / 128) + FixedMul(partial, xstep));

% Step through map blocks.
% Count is present to prevent a round off error from skipping the break.
mapx = xt1;
mapy = yt1;

for count = 0:63
    if bitand(flags, E.PT_ADDLINES) ~= 0
        if ~P_BlockLinesIterator(d, mapx, mapy, @PIT_AddLineIntercepts)
            r = false;  % early out
            return;
        end
    end
    if bitand(flags, E.PT_ADDTHINGS) ~= 0
        if ~P_BlockThingsIterator(d, mapx, mapy, @PIT_AddThingIntercepts)
            r = false;  % early out
            return;
        end
    end
    if mapx == xt2 && mapy == yt2
        break;
    end
    if floor(yintercept / 65536) == mapy
        yintercept = wrap32(yintercept + ystep);
        mapx = mapx + mapxstep;
    elseif floor(xintercept / 65536) == mapx
        xintercept = wrap32(xintercept + xstep);
        mapy = mapy + mapystep;
    end
end
% go through the sorted list
r = P_TraverseIntercepts(d, trav, FRACUNIT);
end

function r = PIT_AddLineIntercepts(d, ld)
%PIT_ADDLINEINTERCEPTS  Adds a line that intercepts the trace to the intercepts list.
%   A line is crossed if its endpoints are on opposite sides of the trace.
%   Returns false if earlyout and a solid line hit.
trace.x = d.trace_x;
trace.y = d.trace_y;
trace.dx = d.trace_dx;
trace.dy = d.trace_dy;
% avoid precision problems with two routines
if trace.dx > 1048576 || trace.dy > 1048576 || trace.dx < -1048576 || trace.dy < -1048576
    s1 = P_PointOnDivlineSide(d.vx(d.ln_v1(ld)), d.vy(d.ln_v1(ld)), trace);
    s2 = P_PointOnDivlineSide(d.vx(d.ln_v2(ld)), d.vy(d.ln_v2(ld)), trace);
else
    s1 = P_PointOnLineSide(d, trace.x, trace.y, ld);
    s2 = P_PointOnLineSide(d, wrap32(trace.x + trace.dx), wrap32(trace.y + trace.dy), ld);
end
if s1 == s2
    r = true;   % line isn't crossed
    return;
end
% hit the line
dl = P_MakeDivline(d, ld);
frac = P_InterceptVector(trace, dl);
if frac < 0
    r = true;   % behind source
    return;
end
% try to early out the check
if d.earlyout && frac < 65536 && d.ln_backsector(ld) == 0
    r = false;  % stop checking
    return;
end
n = d.ic_count + 1;
d.ic_frac(n) = frac;
d.ic_isaline(n) = true;
d.ic_d(n) = ld;
d.ic_count = n;
r = true;   % continue
end

function r = PIT_AddThingIntercepts(d, thing)
%PIT_ADDTHINGINTERCEPTS  Adds a thing that intercepts the trace to the intercepts list.
trace.x = d.trace_x;
trace.y = d.trace_y;
trace.dx = d.trace_dx;
trace.dy = d.trace_dy;
% (trace.dx ^ trace.dy) > 0: the sign bits agree and the values differ.
tracepositive = (trace.dx < 0) == (trace.dy < 0) && trace.dx ~= trace.dy;
tx = d.mo_x(thing);
ty = d.mo_y(thing);
radius = d.mo_radius(thing);
% check a corner to corner crossection for hit
if tracepositive
    x1 = wrap32(tx - radius);
    y1 = wrap32(ty + radius);
    x2 = wrap32(tx + radius);
    y2 = wrap32(ty - radius);
else
    x1 = wrap32(tx - radius);
    y1 = wrap32(ty - radius);
    x2 = wrap32(tx + radius);
    y2 = wrap32(ty + radius);
end
s1 = P_PointOnDivlineSide(x1, y1, trace);
s2 = P_PointOnDivlineSide(x2, y2, trace);
if s1 == s2
    r = true;   % line isn't crossed
    return;
end
dl.x = x1;
dl.y = y1;
dl.dx = wrap32(x2 - x1);
dl.dy = wrap32(y2 - y1);
frac = P_InterceptVector(trace, dl);
if frac < 0
    r = true;   % behind source
    return;
end
n = d.ic_count + 1;
d.ic_frac(n) = frac;
d.ic_isaline(n) = false;
d.ic_d(n) = thing;
d.ic_count = n;
r = true;   % keep going
end
