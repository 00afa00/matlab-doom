function r = P_CheckSight(d, t1, t2)
%P_CHECKSIGHT  True if a straight line between t1 and t2 is unobstructed. Uses REJECT.
% First check for trivial rejection.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

% Determine subsector entries in REJECT table. Sector numbers are 0-based here.
s1 = d.ss_sector(d.mo_subsector(t1)) - 1;
s2 = d.ss_sector(d.mo_subsector(t2)) - 1;
pnum = s1 * d.numsectors + s2;
bytenum = floor(pnum / 8);
bitnum = 2 ^ mod(pnum, 8);

% Check in REJECT table.
if bitand(d.rejectmatrix(bytenum + 1), bitnum) ~= 0
    d.sightcounts(1) = d.sightcounts(1) + 1;

    % can't possibly be connected
    r = false;
    return;
end

% An unobstructed LOS is possible.
% Now look from eyes of t1 to any part of t2.
d.sightcounts(2) = d.sightcounts(2) + 1;

d.validcount = d.validcount + 1;

d.sightzstart = wrap32(d.mo_z(t1) + d.mo_height(t1) - floor(d.mo_height(t1) / 4));
d.topslope = wrap32(d.mo_z(t2) + d.mo_height(t2) - d.sightzstart);
d.bottomslope = wrap32(d.mo_z(t2) - d.sightzstart);

d.strace_x = d.mo_x(t1);
d.strace_y = d.mo_y(t1);
d.t2x = d.mo_x(t2);
d.t2y = d.mo_y(t2);
d.strace_dx = wrap32(d.mo_x(t2) - d.mo_x(t1));
d.strace_dy = wrap32(d.mo_y(t2) - d.mo_y(t1));

% the head node is the last node output
r = P_CrossBSPNode(d, d.numnodes - 1);
end

function s = P_DivlineSide(x, y, nx, ny, ndx, ndy)
%P_DIVLINESIDE  Returns side 0 (front), 1 (back), or 2 (on). The divline comes as four numbers.
if ndx == 0
    if x == nx
        s = 2;
        return;
    end
    if x <= nx
        s = double(ndy > 0);
    else
        s = double(ndy < 0);
    end
    return;
end
if ndy == 0
    % C compares x with node->y here. That is kept.
    if x == ny
        s = 2;
        return;
    end
    if y <= ny
        s = double(ndx < 0);
    else
        s = double(ndx > 0);
    end
    return;
end
dx = wrap32(x - nx);
dy = wrap32(y - ny);
left = floor(ndy / 65536) * floor(dx / 65536);
right = floor(dy / 65536) * floor(ndx / 65536);
if right < left
    s = 0;      % front side
    return;
end
if left == right
    s = 2;
    return;
end
s = 1;          % back side
end

function frac = P_InterceptVector2(v2, v1)
%P_INTERCEPTVECTOR2  The fractional intercept point along the first divline.
den = wrap32(FixedMul(floor(v1.dy / 256), v2.dx) - FixedMul(floor(v1.dx / 256), v2.dy));
if den == 0
    frac = 0;
    return;
end
num = wrap32(FixedMul(floor(wrap32(v1.x - v2.x) / 256), v1.dy) ...
    + FixedMul(floor(wrap32(v2.y - v1.y) / 256), v1.dx));
frac = FixedDiv(num, den);
end

function r = P_CrossSubsector(d, num)
%P_CROSSSUBSECTOR  True if strace crosses the given subsector, 0-based, successfully.
sub = num + 1;
sx = d.strace_x;
sy = d.strace_y;
sdx = d.strace_dx;
sdy = d.strace_dy;

% check lines
first = d.ss_firstline(sub);
for seg = first:(first + d.ss_numlines(sub) - 1)
    line = d.seg_linedef(seg);

    % allready checked other side?
    if d.ln_validcount(line) == d.validcount
        continue;
    end

    d.ln_validcount(line) = d.validcount;

    v1 = d.ln_v1(line);
    v2 = d.ln_v2(line);
    v1x = d.vx(v1);
    v1y = d.vy(v1);
    v2x = d.vx(v2);
    v2y = d.vy(v2);
    s1 = P_DivlineSide(v1x, v1y, sx, sy, sdx, sdy);
    s2 = P_DivlineSide(v2x, v2y, sx, sy, sdx, sdy);

    % line isn't crossed?
    if s1 == s2
        continue;
    end

    divldx = wrap32(v2x - v1x);
    divldy = wrap32(v2y - v1y);
    s1 = P_DivlineSide(sx, sy, v1x, v1y, divldx, divldy);
    s2 = P_DivlineSide(d.t2x, d.t2y, v1x, v1y, divldx, divldy);

    % line isn't crossed?
    if s1 == s2
        continue;
    end

    % stop because it is not two sided anyway
    % might do this after updating validcount?
    if bitand(d.ln_flags(line), d.E.ML_TWOSIDED) == 0
        r = false;
        return;
    end

    % crosses a two sided line
    front = d.seg_frontsector(seg);
    back = d.seg_backsector(seg);

    % no wall to block sight with?
    if d.sec_floorheight(front) == d.sec_floorheight(back) ...
            && d.sec_ceilingheight(front) == d.sec_ceilingheight(back)
        continue;
    end

    % possible occluder
    % because of ceiling height differences
    if d.sec_ceilingheight(front) < d.sec_ceilingheight(back)
        opentop = d.sec_ceilingheight(front);
    else
        opentop = d.sec_ceilingheight(back);
    end

    % because of ceiling height differences
    if d.sec_floorheight(front) > d.sec_floorheight(back)
        openbottom = d.sec_floorheight(front);
    else
        openbottom = d.sec_floorheight(back);
    end

    % quick test for totally closed doors
    if openbottom >= opentop
        r = false;  % stop
        return;
    end

    strace.x = sx;
    strace.y = sy;
    strace.dx = sdx;
    strace.dy = sdy;
    divl.x = v1x;
    divl.y = v1y;
    divl.dx = divldx;
    divl.dy = divldy;
    frac = P_InterceptVector2(strace, divl);

    if d.sec_floorheight(front) ~= d.sec_floorheight(back)
        slope = FixedDiv(wrap32(openbottom - d.sightzstart), frac);
        if slope > d.bottomslope
            d.bottomslope = slope;
        end
    end

    if d.sec_ceilingheight(front) ~= d.sec_ceilingheight(back)
        slope = FixedDiv(wrap32(opentop - d.sightzstart), frac);
        if slope < d.topslope
            d.topslope = slope;
        end
    end

    if d.topslope <= d.bottomslope
        r = false;  % stop
        return;
    end
end
% passed the subsector ok
r = true;
end

function r = P_CrossBSPNode(d, bspnum)
%P_CROSSBSPNODE  True if strace crosses the given node, a raw C number, successfully.
% -1 comes only from a map with no nodes. It has the NF_SUBSECTOR bit in C.
if bspnum == -1
    r = P_CrossSubsector(d, 0);
    return;
end
if bitand(bspnum, 32768) ~= 0
    r = P_CrossSubsector(d, bspnum - 32768);
    return;
end

bsp = bspnum + 1;
nx = d.nd_x(bsp);
ny = d.nd_y(bsp);
ndx = d.nd_dx(bsp);
ndy = d.nd_dy(bsp);

% decide which side the start point is on
side = P_DivlineSide(d.strace_x, d.strace_y, nx, ny, ndx, ndy);
if side == 2
    side = 0;   % an "on" should cross both sides
end

% cross the starting side
if ~P_CrossBSPNode(d, d.nd_children(bsp, side + 1))
    r = false;
    return;
end

% the partition plane is crossed here
if side == P_DivlineSide(d.t2x, d.t2y, nx, ny, ndx, ndy)
    % the line doesn't touch the other side
    r = true;
    return;
end

% cross the ending side: children[side ^ 1]
r = P_CrossBSPNode(d, d.nd_children(bsp, 2 - side));
end
