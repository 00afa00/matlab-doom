function R_StoreWallRange(d, start, stop)
%R_STOREWALLRANGE  A wall segment will be drawn between start and stop pixels (inclusive).
%   The columns are queued for R_FlushColumns, in C's order.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

ANG90 = 1073741824;
ANG180 = 2147483648;

% don't overflow and crash
ds = d.ds_p + 1;
if ds == 257
    return;
end

if start >= d.viewwidth || start > stop
    error('doom:R_StoreWallRange', 'Bad R_RenderWallRange: %d to %d', start, stop);
end

curline = d.curline;
sidedef = d.seg_sidedef(curline);
linedef = d.seg_linedef(curline);
frontsector = d.frontsector;
backsector = d.backsector;
viewz = d.viewz;
viewangle = d.viewangle;
xtoviewangle = d.xtoviewangle;
finesine = d.finesine;
skyflatnum = d.skyflatnum;
rw_angle1 = d.rw_angle1;
v1 = d.seg_v1(curline);
v1x = d.vx(v1);
v1y = d.vy(v1);

% mark the segment as visible for auto map
flags = d.ln_flags(linedef);
if bitand(flags, 256) == 0
    d.ln_flags(linedef) = flags + 256;
end

% calculate rw_distance for scale calculation
rw_normalangle = d.seg_angle(curline) + ANG90;
if rw_normalangle >= 4294967296, rw_normalangle = rw_normalangle - 4294967296; end
% abs of a C int
offsetangle = rw_normalangle - rw_angle1;
if offsetangle >= ANG180
    offsetangle = offsetangle - 4294967296;
elseif offsetangle < -ANG180
    offsetangle = offsetangle + 4294967296;
end
offsetangle = abs(offsetangle);

if offsetangle > ANG90
    offsetangle = ANG90;
end

distangle = ANG90 - offsetangle;
hyp = R_PointToDist(d, v1x, v1y);
sineval = finesine(floor(distangle / 524288) + 1);
rw_distance = FixedMul(hyp, sineval);

d.dseg_x1(ds) = start;
d.dseg_x2(ds) = stop;
d.dseg_curline(ds) = curline;
rw_x = start;
rw_stopx = stop + 1;

% calculate scale at both ends and step
projection = d.projection;
detailshift = d.detailshift;
rw_scale = scaleFromGlobalAngle(d, mod(viewangle + xtoviewangle(start + 1), 4294967296), viewangle, ...
    rw_normalangle, rw_distance, projection, detailshift);
d.dseg_scale1(ds) = rw_scale;

rw_scalestep = d.rw_scalestep;
if stop > start
    scale2 = scaleFromGlobalAngle(d, mod(viewangle + xtoviewangle(stop + 1), 4294967296), viewangle, ...
        rw_normalangle, rw_distance, projection, detailshift);
    d.dseg_scale2(ds) = scale2;
    rw_scalestep = fix((scale2 - rw_scale) / (stop - start));
    d.dseg_scalestep(ds) = rw_scalestep;
    d.rw_scalestep = rw_scalestep;
else
    d.dseg_scale2(ds) = rw_scale;
end

% calculate texture boundaries and decide if floor / ceiling marks are needed
frontceil = d.sec_ceilingheight(frontsector);
frontfloor = d.sec_floorheight(frontsector);
frontceilpic = d.sec_ceilingpic(frontsector);
frontlight = d.sec_lightlevel(frontsector);
worldtop = frontceil - viewz;
worldbottom = frontfloor - viewz;

midtexture = 0;
toptexture = 0;
bottomtexture = 0;
maskedtexture = false;
maskedtexturecol = -1;
d.dseg_maskedtexturecol(ds) = -1;
lastopening = d.lastopening;
rw_midtexturemid = 0;
worldhigh = d.worldhigh;
worldlow = d.worldlow;
rw_toptexturemid = d.rw_toptexturemid;
rw_bottomtexturemid = d.rw_bottomtexturemid;

if backsector == 0
    % single sided line
    midtexture = d.texturetranslation(d.sd_midtexture(sidedef) + 1);
    % a single sided line is terminal, so it must mark ends
    markfloor = true;
    markceiling = true;
    if bitand(flags, 16)                    % ML_DONTPEGBOTTOM
        vtop = frontfloor + d.textureheight(d.sd_midtexture(sidedef) + 1);
        % bottom of texture at bottom
        rw_midtexturemid = vtop - viewz;
    else
        % top of texture at top
        rw_midtexturemid = worldtop;
    end
    rw_midtexturemid = rw_midtexturemid + d.sd_rowoffset(sidedef);

    silhouette = 3;
    sprtopclip = 320;                       % screenheightarray
    sprbottomclip = 0;                      % negonearray
    d.dseg_bsilheight(ds) = 2147483647;
    d.dseg_tsilheight(ds) = -2147483648;
else
    % two sided line
    backceil = d.sec_ceilingheight(backsector);
    backfloor = d.sec_floorheight(backsector);
    backceilpic = d.sec_ceilingpic(backsector);
    backlight = d.sec_lightlevel(backsector);
    backfloorpic = d.sec_floorpic(backsector);
    sprtopclip = -1;
    sprbottomclip = -1;
    silhouette = 0;

    if frontfloor > backfloor
        silhouette = 1;
        d.dseg_bsilheight(ds) = frontfloor;
    elseif backfloor > viewz
        silhouette = 1;
        d.dseg_bsilheight(ds) = 2147483647;
    end

    if frontceil < backceil
        silhouette = bitor(silhouette, 2);
        d.dseg_tsilheight(ds) = frontceil;
    elseif backceil < viewz
        silhouette = bitor(silhouette, 2);
        d.dseg_tsilheight(ds) = -2147483648;
    end

    if backceil <= frontfloor
        sprbottomclip = 0;
        d.dseg_bsilheight(ds) = 2147483647;
        silhouette = bitor(silhouette, 1);
    end

    if backfloor >= frontceil
        sprtopclip = 320;
        d.dseg_tsilheight(ds) = -2147483648;
        silhouette = bitor(silhouette, 2);
    end

    worldhigh = backceil - viewz;
    worldlow = backfloor - viewz;

    % hack to allow height changes in outdoor areas
    if frontceilpic == skyflatnum && backceilpic == skyflatnum
        worldtop = worldhigh;
    end

    % same plane on both sides?
    markfloor = worldlow ~= worldbottom || backfloorpic ~= d.sec_floorpic(frontsector) ...
        || backlight ~= frontlight;

    markceiling = worldhigh ~= worldtop || backceilpic ~= frontceilpic || backlight ~= frontlight;

    if backceil <= frontfloor || backfloor >= frontceil
        % closed door
        markceiling = true;
        markfloor = true;
    end

    if worldhigh < worldtop
        % top texture
        toptexture = d.texturetranslation(d.sd_toptexture(sidedef) + 1);
        if bitand(flags, 8)                 % ML_DONTPEGTOP
            % top of texture at top
            rw_toptexturemid = worldtop;
        else
            vtop = backceil + d.textureheight(d.sd_toptexture(sidedef) + 1);
            % bottom of texture
            rw_toptexturemid = vtop - viewz;
        end
    end
    if worldlow > worldbottom
        % bottom texture
        bottomtexture = d.texturetranslation(d.sd_bottomtexture(sidedef) + 1);

        if bitand(flags, 16)                % ML_DONTPEGBOTTOM
            % bottom of texture at bottom, top of texture at top
            rw_bottomtexturemid = worldtop;
        else                                % top of texture at top
            rw_bottomtexturemid = worldlow;
        end
    end
    rw_toptexturemid = rw_toptexturemid + d.sd_rowoffset(sidedef);
    rw_bottomtexturemid = rw_bottomtexturemid + d.sd_rowoffset(sidedef);

    % allocate space for masked texture tables
    if d.sd_midtexture(sidedef)
        % masked midtexture
        maskedtexture = true;
        maskedtexturecol = lastopening - rw_x;
        d.dseg_maskedtexturecol(ds) = maskedtexturecol;
        lastopening = lastopening + rw_stopx - rw_x;
    end
end
d.rw_toptexturemid = rw_toptexturemid;
d.rw_bottomtexturemid = rw_bottomtexturemid;

% calculate rw_offset (only needed for textured lines)
segtextured = midtexture ~= 0 || toptexture ~= 0 || bottomtexture ~= 0 || maskedtexture;
rw_offset = 0;
rw_centerangle = 0;

if segtextured
    diff = rw_normalangle - rw_angle1;
    if diff < 0, diff = diff + 4294967296; end
    offsetangle = diff;

    if offsetangle > ANG180
        offsetangle = 4294967296 - offsetangle;
    end

    if offsetangle > ANG90
        offsetangle = ANG90;
    end

    sineval = finesine(floor(offsetangle / 524288) + 1);
    rw_offset = FixedMul(hyp, sineval);

    if diff < ANG180
        rw_offset = -rw_offset;
    end

    rw_offset = rw_offset + d.sd_textureoffset(sidedef) + d.seg_offset(curline);
    rw_centerangle = mod(ANG90 + viewangle - rw_normalangle, 4294967296);

    % calculate light table: use different light tables for horizontal / vertical / diagonal
    if ~d.fixedcolormap
        lightnum = floor(frontlight / 16) + d.extralight;

        v2 = d.seg_v2(curline);
        if v1y == d.vy(v2)
            lightnum = lightnum - 1;
        elseif v1x == d.vx(v2)
            lightnum = lightnum + 1;
        end

        if lightnum < 0
            d.walllights = d.scalelight(1, :);
        elseif lightnum >= 16
            d.walllights = d.scalelight(16, :);
        else
            d.walllights = d.scalelight(lightnum + 1, :);
        end
    end
end

% if a floor / ceiling plane is on the wrong side of the view plane, it is definitely
% invisible and doesn't need to be marked.
if frontfloor >= viewz
    % above view plane
    markfloor = false;
end

if frontceil <= viewz && frontceilpic ~= skyflatnum
    % below view plane
    markceiling = false;
end

% calculate incremental stepping values for texture edges
worldtop = floor(worldtop / 16);
worldbottom = floor(worldbottom / 16);

centeryfrac4 = floor(d.centeryfrac / 16);
topstep = -FixedMul(rw_scalestep, worldtop);
topfrac = centeryfrac4 - FixedMul(worldtop, rw_scale);

bottomstep = -FixedMul(rw_scalestep, worldbottom);
bottomfrac = centeryfrac4 - FixedMul(worldbottom, rw_scale);

pixhigh = d.pixhigh;
pixlow = d.pixlow;
pixhighstep = d.pixhighstep;
pixlowstep = d.pixlowstep;

if backsector
    worldhigh = floor(worldhigh / 16);
    worldlow = floor(worldlow / 16);

    if worldhigh < worldtop
        pixhigh = centeryfrac4 - FixedMul(worldhigh, rw_scale);
        pixhighstep = -FixedMul(rw_scalestep, worldhigh);
    end

    if worldlow > worldbottom
        pixlow = centeryfrac4 - FixedMul(worldlow, rw_scale);
        pixlowstep = -FixedMul(rw_scalestep, worldlow);
    end
end
d.worldhigh = worldhigh;
d.worldlow = worldlow;

% render it
ceilingplane = d.ceilingplane;
floorplane = d.floorplane;
if markceiling
    ceilingplane = R_CheckPlane(d, ceilingplane, rw_x, rw_stopx - 1);
    d.ceilingplane = ceilingplane;
end

if markfloor
    floorplane = R_CheckPlane(d, floorplane, rw_x, rw_stopx - 1);
    d.floorplane = floorplane;
end

%% ---- R_RenderSegLoop: everything here is taken out of d, for speed ----
ceilingclip = d.ceilingclip;
floorclip = d.floorclip;
d.ceilingclip = [];
d.floorclip = [];
pl_top = d.pl_top;
pl_bottom = d.pl_bottom;
d.pl_top = [];
d.pl_bottom = [];
col_n = d.col_n;
col_x = d.col_x;
col_x2 = d.col_x2;
col_yl = d.col_yl;
col_yh = d.col_yh;
col_frac = d.col_frac;
col_iscale = d.col_iscale;
col_src = d.col_src;
col_cmap = d.col_cmap;
d.col_x = [];
d.col_x2 = [];
d.col_yl = [];
d.col_yh = [];
d.col_frac = [];
d.col_iscale = [];
d.col_src = [];
d.col_cmap = [];
columnofs = d.columnofs;
low = detailshift ~= 0;
centery = d.centery;
viewheight = d.viewheight;
walllights = d.walllights;
tangent = d.finetangent_ext;
masklist = [];
if maskedtexture, masklist = zeros(rw_stopx - rw_x, 1); end

if midtexture
    midw = d.texturewidthmask(midtexture + 1) + 1;
    midpos = d.texturecolpos{midtexture + 1};
end
if toptexture
    topw = d.texturewidthmask(toptexture + 1) + 1;
    toppos = d.texturecolpos{toptexture + 1};
end
if bottomtexture
    botw = d.texturewidthmask(bottomtexture + 1) + 1;
    botpos = d.texturecolpos{bottomtexture + 1};
end

% The values below stay the same if the seg has no texture. C keeps old ones in globals, unused.
dc_x = 0;
dc_iscale = 0;
dc_colormap = 0;
tc = 0;

for x = rw_x : rw_stopx - 1
    xi = x + 1;
    cc = ceilingclip(xi);
    fc = floorclip(xi);

    % mark floor / ceiling areas
    yl = topfrac + 4095;
    if yl >= 2147483648, yl = yl - 4294967296; end
    yl = floor(yl / 4096);

    % no space above wall?
    if yl < cc + 1
        yl = cc + 1;
    end

    if markceiling
        top = cc + 1;
        bottom = yl - 1;

        if bottom >= fc
            bottom = fc - 1;
        end

        if top <= bottom
            pl_top(xi + 1, ceilingplane) = top;
            pl_bottom(xi + 1, ceilingplane) = bottom;
        end
    end

    yh = floor(bottomfrac / 4096);

    if yh >= fc
        yh = fc - 1;
    end

    if markfloor
        top = yh + 1;
        bottom = fc - 1;
        if top <= cc
            top = cc + 1;
        end
        if top <= bottom
            pl_top(xi + 1, floorplane) = top;
            pl_bottom(xi + 1, floorplane) = bottom;
        end
    end

    % texturecolumn and lighting are independent of wall tiers
    if segtextured
        % calculate texture offset
        angle = rw_centerangle + xtoviewangle(xi);
        if angle >= 4294967296, angle = angle - 4294967296; end
        tan_ = tangent(floor(angle / 524288) + 1);
        % FixedMul(finetangent[angle], rw_distance)
        high_ = floor(tan_ / 65536);
        r = high_ * rw_distance + floor((tan_ - high_ * 65536) * rw_distance / 65536);
        if r >= 2147483648 || r < -2147483648
            r = mod(r + 2147483648, 4294967296) - 2147483648;
        end
        tc = rw_offset - r;
        if tc >= 2147483648 || tc < -2147483648
            tc = mod(tc + 2147483648, 4294967296) - 2147483648;
        end
        tc = floor(tc / 65536);
        % calculate lighting
        index = floor(rw_scale / 4096);

        if index >= 48 || index < 0
            index = 47;
        end

        dc_colormap = walllights(index + 1);
        dc_x = x;
        if rw_scale > 0
            dc_iscale = floor(4294967295 / rw_scale);
        else
            dc_iscale = floor(4294967295 / (rw_scale + 4294967296));
        end
        if dc_iscale >= 2147483648, dc_iscale = dc_iscale - 4294967296; end
    end

    % draw the wall tiers
    if midtexture
        % single sided line
        if yh >= yl
            if dc_x >= 320 || yl < 0 || yh >= 200
                error('doom:R_DrawColumn', 'R_DrawColumn: %d to %d at %d', yl, yh, dc_x);
            end
            col_n = col_n + 1;
            if low
                dc_x = dc_x * 2;
                col_x2(col_n) = columnofs(dc_x + 2);
            end
            col_x(col_n) = columnofs(dc_x + 1);
            col_yl(col_n) = yl;
            col_yh(col_n) = yh;
            col_frac(col_n) = rw_midtexturemid + (yl - centery) * dc_iscale;
            col_iscale(col_n) = dc_iscale;
            col_src(col_n) = midpos(tc - midw * floor(tc / midw) + 1);
            col_cmap(col_n) = dc_colormap;
        end
        ceilingclip(xi) = viewheight;
        floorclip(xi) = -1;
    else
        % two sided line
        if toptexture
            % top wall
            mid = floor(pixhigh / 4096);
            pixhigh = pixhigh + pixhighstep;
            if pixhigh >= 2147483648 || pixhigh < -2147483648
                pixhigh = mod(pixhigh + 2147483648, 4294967296) - 2147483648;
            end

            if mid >= fc
                mid = fc - 1;
            end

            if mid >= yl
                if dc_x >= 320 || yl < 0 || mid >= 200
                    error('doom:R_DrawColumn', 'R_DrawColumn: %d to %d at %d', yl, mid, dc_x);
                end
                col_n = col_n + 1;
                if low
                    dc_x = dc_x * 2;
                    col_x2(col_n) = columnofs(dc_x + 2);
                end
                col_x(col_n) = columnofs(dc_x + 1);
                col_yl(col_n) = yl;
                col_yh(col_n) = mid;
                col_frac(col_n) = rw_toptexturemid + (yl - centery) * dc_iscale;
                col_iscale(col_n) = dc_iscale;
                col_src(col_n) = toppos(tc - topw * floor(tc / topw) + 1);
                col_cmap(col_n) = dc_colormap;
                cc = mid;
            else
                cc = yl - 1;
            end
            if cc > 32767 || cc < -32768, cc = mod(cc + 32768, 65536) - 32768; end
            ceilingclip(xi) = cc;
        else
            % no top wall
            if markceiling
                cc = yl - 1;
                if cc > 32767 || cc < -32768, cc = mod(cc + 32768, 65536) - 32768; end
                ceilingclip(xi) = cc;
            end
        end

        if bottomtexture
            % bottom wall
            mid = pixlow + 4095;
            if mid >= 2147483648, mid = mid - 4294967296; end
            mid = floor(mid / 4096);
            pixlow = pixlow + pixlowstep;
            if pixlow >= 2147483648 || pixlow < -2147483648
                pixlow = mod(pixlow + 2147483648, 4294967296) - 2147483648;
            end

            % no space above wall?
            if mid <= cc
                mid = cc + 1;
            end

            if mid <= yh
                if dc_x >= 320 || mid < 0 || yh >= 200
                    error('doom:R_DrawColumn', 'R_DrawColumn: %d to %d at %d', mid, yh, dc_x);
                end
                col_n = col_n + 1;
                if low
                    dc_x = dc_x * 2;
                    col_x2(col_n) = columnofs(dc_x + 2);
                end
                col_x(col_n) = columnofs(dc_x + 1);
                col_yl(col_n) = mid;
                col_yh(col_n) = yh;
                col_frac(col_n) = rw_bottomtexturemid + (mid - centery) * dc_iscale;
                col_iscale(col_n) = dc_iscale;
                col_src(col_n) = botpos(tc - botw * floor(tc / botw) + 1);
                col_cmap(col_n) = dc_colormap;
                fc = mid;
            else
                fc = yh + 1;
            end
            if fc > 32767 || fc < -32768, fc = mod(fc + 32768, 65536) - 32768; end
            floorclip(xi) = fc;
        else
            % no bottom wall
            if markfloor
                fc = yh + 1;
                if fc > 32767 || fc < -32768, fc = mod(fc + 32768, 65536) - 32768; end
                floorclip(xi) = fc;
            end
        end

        if maskedtexture
            % save texturecol for backdrawing of masked mid texture
            masklist(x - rw_x + 1) = tc; %#ok<AGROW>
        end
    end

    rw_scale = rw_scale + rw_scalestep;
    if rw_scale >= 2147483648 || rw_scale < -2147483648
        rw_scale = mod(rw_scale + 2147483648, 4294967296) - 2147483648;
    end
    topfrac = topfrac + topstep;
    if topfrac >= 2147483648 || topfrac < -2147483648
        topfrac = mod(topfrac + 2147483648, 4294967296) - 2147483648;
    end
    bottomfrac = bottomfrac + bottomstep;
    if bottomfrac >= 2147483648 || bottomfrac < -2147483648
        bottomfrac = mod(bottomfrac + 2147483648, 4294967296) - 2147483648;
    end
end

d.ceilingclip = ceilingclip;
d.floorclip = floorclip;
d.pl_top = pl_top;
d.pl_bottom = pl_bottom;
d.col_n = col_n;
d.col_x = col_x;
d.col_x2 = col_x2;
d.col_yl = col_yl;
d.col_yh = col_yh;
d.col_frac = col_frac;
d.col_iscale = col_iscale;
d.col_src = col_src;
d.col_cmap = col_cmap;
d.pixhigh = pixhigh;
d.pixlow = pixlow;
d.pixhighstep = pixhighstep;
d.pixlowstep = pixlowstep;
if maskedtexture
    d.openings(maskedtexturecol + rw_x + (1 : rw_stopx - rw_x)) = masklist;
end

% save sprite clipping info
if (bitand(silhouette, 2) || maskedtexture) && sprtopclip == -1
    d.openings(lastopening + (1 : rw_stopx - start)) = ceilingclip(start + 1 : rw_stopx);
    sprtopclip = lastopening - start;
    lastopening = lastopening + rw_stopx - start;
end

if (bitand(silhouette, 1) || maskedtexture) && sprbottomclip == -1
    d.openings(lastopening + (1 : rw_stopx - start)) = floorclip(start + 1 : rw_stopx);
    sprbottomclip = lastopening - start;
    lastopening = lastopening + rw_stopx - start;
end

if maskedtexture && bitand(silhouette, 2) == 0
    silhouette = bitor(silhouette, 2);
    d.dseg_tsilheight(ds) = -2147483648;
end
if maskedtexture && bitand(silhouette, 1) == 0
    silhouette = bitor(silhouette, 1);
    d.dseg_bsilheight(ds) = 2147483647;
end
d.lastopening = lastopening;
d.dseg_silhouette(ds) = silhouette;
d.dseg_sprtopclip(ds) = sprtopclip;
d.dseg_sprbottomclip(ds) = sprbottomclip;
d.ds_p = ds;
end

function scale = scaleFromGlobalAngle(d, visangle, viewangle, rw_normalangle, rw_distance, projection, detailshift)
% R_ScaleFromGlobalAngle. The texture mapping scale for the current line at the given angle.
anglea = mod(1073741824 + visangle - viewangle, 4294967296);
angleb = mod(1073741824 + visangle - rw_normalangle, 4294967296);
sinea = sineSigned(d, floor(anglea / 524288));
sineb = sineSigned(d, floor(angleb / 524288));
num = wrap32(FixedMul(projection, sineb) * 2 ^ detailshift);
den = FixedMul(rw_distance, sinea);
if den > floor(num / 65536)
    scale = FixedDiv(num, den);
    if scale > 4194304
        scale = 4194304;
    elseif scale < 256
        scale = 256;
    end
else
    scale = 4194304;
end
end

function s = sineSigned(d, i)
% anglea and angleb are ints in C, so a top bit set makes a negative index. Then the C
% program reads what is before finesine in its memory: 7 zeros, and before them tantoangle.
if i < 4096
    s = d.finesine(i + 1);
else
    k = 8192 - i;
    if k >= 8 && k <= 2056
        s = d.tantoangle(2056 - k + 1);
    else
        s = 0;
    end
end
end
