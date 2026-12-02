function R_DrawPlanes(d)
%R_DRAWPLANES  At the end of each frame. Spans and sky columns are queued, then drawn.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.ds_p > 256
    error('doom:R_DrawPlanes', 'R_DrawPlanes: drawsegs overflow (%d)', d.ds_p);
end
if d.lastvisplane > 128
    error('doom:R_DrawPlanes', 'R_DrawPlanes: visplane overflow (%d)', d.lastvisplane);
end
if d.lastopening - 640 > 20480
    error('doom:R_DrawPlanes', 'R_DrawPlanes: opening overflow (%d)', d.lastopening - 640);
end

skyflatnum = d.skyflatnum;
viewz = d.viewz;
extralight = d.extralight;
fixedcolormap = d.fixedcolormap;
viewangle = d.viewangle;
viewwidth = d.viewwidth;
viewheight = d.viewheight;
viewx = d.viewx;
viewy = d.viewy;
basexscale = d.basexscale;
baseyscale = d.baseyscale;
xtoviewangle = d.xtoviewangle;
finesine = d.finesine;
finecosine = d.finecosine;
yslope = d.yslope;
distscale = d.distscale;
zlight = d.zlight;
spanstart = d.spanstart;
cachedheight = d.cachedheight;
cacheddistance = d.cacheddistance;
cachedxstep = d.cachedxstep;
cachedystep = d.cachedystep;
low = d.detailshift ~= 0;

span_n = 0;
span_y = d.span_y;
span_x = d.span_x;
span_count = d.span_count;
span_xfrac = d.span_xfrac;
span_yfrac = d.span_yfrac;
span_xstep = d.span_xstep;
span_ystep = d.span_ystep;
span_cmap = d.span_cmap;
span_src = d.span_src;
d.span_y = []; d.span_x = []; d.span_count = []; d.span_xfrac = []; d.span_yfrac = [];
d.span_xstep = []; d.span_ystep = []; d.span_cmap = []; d.span_src = [];

for pl = 1 : d.lastvisplane
    minx = d.pl_minx(pl);
    maxx = d.pl_maxx(pl);
    if minx > maxx
        continue;
    end
    top = d.pl_top(:, pl);
    bottom = d.pl_bottom(:, pl);

    % sky flat
    if d.pl_picnum(pl) == skyflatnum
        % The spans so far come first.
        if span_n > 0
            flushSpans(d, span_n, span_y, span_x, span_count, span_xfrac, span_yfrac, span_xstep, ...
                span_ystep, span_cmap, span_src);
            span_n = 0;
        end
        dc_iscale = floor(d.pspriteiscale / 2 ^ d.detailshift);

        % Sky is allways drawn full bright, i.e. colormaps[0] is used.
        % Because of this hack, sky is not affected by INVUL inverse mapping.
        centery = d.centery;
        skytexturemid = d.skytexturemid;
        skytexture = d.skytexture;
        w = d.texturewidthmask(skytexture + 1) + 1;
        colpos = d.texturecolpos{skytexture + 1};
        col_n = d.col_n;
        for x = minx:maxx
            dc_yl = top(x + 2);
            dc_yh = bottom(x + 2);

            if dc_yl <= dc_yh
                angle = floor(mod(viewangle + xtoviewangle(x + 1), 4294967296) / 4194304);
                if x >= 320 || dc_yl < 0 || dc_yh >= 200
                    error('doom:R_DrawColumn', 'R_DrawColumn: %d to %d at %d', dc_yl, dc_yh, x);
                end
                col_n = col_n + 1;
                dc_x = x;
                if low
                    dc_x = x * 2;
                    d.col_x2(col_n) = d.columnofs(dc_x + 2);
                end
                d.col_x(col_n) = d.columnofs(dc_x + 1);
                d.col_yl(col_n) = dc_yl;
                d.col_yh(col_n) = dc_yh;
                d.col_frac(col_n) = skytexturemid + (dc_yl - centery) * dc_iscale;
                d.col_iscale(col_n) = dc_iscale;
                d.col_src(col_n) = colpos(angle - w * floor(angle / w) + 1);
                d.col_cmap(col_n) = 0;
            end
        end
        d.col_n = col_n;
        R_FlushColumns(d);
        continue;
    end

    % regular flat
    ds_source = d.lump_pos(d.firstflat + d.flattranslation(d.pl_picnum(pl) + 1));

    planeheight = abs(d.pl_height(pl) - viewz);
    light = floor(d.pl_lightlevel(pl) / 16) + extralight;

    if light >= 16
        light = 15;
    end

    if light < 0
        light = 0;
    end

    planezlight = zlight(light + 1, :);

    top(maxx + 3) = 255;
    top(minx + 1) = 255;

    stop = maxx + 1;

    t1 = top(minx + 1);
    b1 = bottom(minx + 1);
    for x = minx:stop
        t2 = top(x + 2);
        b2 = bottom(x + 2);
        % R_MakeSpans(x, t1, b1, t2, b2)
        % First the top spans that end here, then the bottom ones. Taking a bottom one cannot
        % make the first condition true again, so this one loop is C's two loops.
        while (t1 < t2 && t1 <= b1) || (b1 > b2 && b1 >= t1)
            if t1 < t2 && t1 <= b1
                y = t1;
                t1 = t1 + 1;
            else
                y = b1;
                b1 = b1 - 1;
            end
            % R_MapPlane(y, spanstart[y], x - 1)
            x1 = spanstart(y + 1);
            x2 = x - 1;
            if x2 < x1 || x1 < 0 || x2 >= viewwidth || y > viewheight
                error('doom:R_MapPlane', 'R_MapPlane: %d, %d at %d', x1, x2, y);
            end
            if planeheight ~= cachedheight(y + 1)
                cachedheight(y + 1) = planeheight;
                % FixedMul(planeheight, yslope[y])
                a = planeheight;
                b = yslope(y + 1);
                high_ = floor(a / 65536);
                distance = high_ * b + floor((a - high_ * 65536) * b / 65536);
                if distance >= 2147483648 || distance < -2147483648
                    distance = mod(distance + 2147483648, 4294967296) - 2147483648;
                end
                cacheddistance(y + 1) = distance;
                % FixedMul(distance, basexscale), FixedMul(distance, baseyscale)
                high_ = floor(distance / 65536);
                low_ = distance - high_ * 65536;
                ds_xstep = high_ * basexscale + floor(low_ * basexscale / 65536);
                if ds_xstep >= 2147483648 || ds_xstep < -2147483648
                    ds_xstep = mod(ds_xstep + 2147483648, 4294967296) - 2147483648;
                end
                ds_ystep = high_ * baseyscale + floor(low_ * baseyscale / 65536);
                if ds_ystep >= 2147483648 || ds_ystep < -2147483648
                    ds_ystep = mod(ds_ystep + 2147483648, 4294967296) - 2147483648;
                end
                cachedxstep(y + 1) = ds_xstep;
                cachedystep(y + 1) = ds_ystep;
            else
                distance = cacheddistance(y + 1);
                ds_xstep = cachedxstep(y + 1);
                ds_ystep = cachedystep(y + 1);
            end

            % length = FixedMul(distance, distscale[x1])
            high_ = floor(distance / 65536);
            b = distscale(x1 + 1);
            len = high_ * b + floor((distance - high_ * 65536) * b / 65536);
            if len >= 2147483648 || len < -2147483648
                len = mod(len + 2147483648, 4294967296) - 2147483648;
            end
            angle = viewangle + xtoviewangle(x1 + 1);
            if angle >= 4294967296, angle = angle - 4294967296; end
            angle = floor(angle / 524288) + 1;
            % FixedMul(finecosine[angle], length)
            a = finecosine(angle);
            high_ = floor(a / 65536);
            ds_xfrac = viewx + high_ * len + floor((a - high_ * 65536) * len / 65536);
            % FixedMul(finesine[angle], length)
            a = finesine(angle);
            high_ = floor(a / 65536);
            ds_yfrac = -viewy - high_ * len - floor((a - high_ * 65536) * len / 65536);

            if fixedcolormap
                ds_colormap = fixedcolormap;
            else
                index = floor(distance / 1048576);

                if index >= 128 || index < 0
                    index = 127;
                end

                ds_colormap = planezlight(index + 1);
            end

            % high or low detail
            span_n = span_n + 1;
            span_y(span_n) = y;
            if low
                % R_DrawSpanLow doubles x1 and x2, and its count, but not the steps.
                span_x(span_n) = d.columnofs(x1 * 2 + 1);
                span_count(span_n) = (x2 - x1) * 2 + 1;
            else
                span_x(span_n) = d.columnofs(x1 + 1);
                span_count(span_n) = x2 - x1 + 1;
            end
            span_xfrac(span_n) = ds_xfrac;
            span_yfrac(span_n) = ds_yfrac;
            span_xstep(span_n) = ds_xstep;
            span_ystep(span_n) = ds_ystep;
            span_cmap(span_n) = ds_colormap;
            span_src(span_n) = ds_source;
        end

        while t2 < t1 && t2 <= b2
            spanstart(t2 + 1) = x;
            t2 = t2 + 1;
        end
        while b2 > b1 && b2 >= t2
            spanstart(b2 + 1) = x;
            b2 = b2 - 1;
        end
        t1 = top(x + 2);
        b1 = bottom(x + 2);
    end
end
if span_n > 0
    flushSpans(d, span_n, span_y, span_x, span_count, span_xfrac, span_yfrac, span_xstep, ...
        span_ystep, span_cmap, span_src);
end
d.span_y = span_y; d.span_x = span_x; d.span_count = span_count; d.span_xfrac = span_xfrac;
d.span_yfrac = span_yfrac; d.span_xstep = span_xstep; d.span_ystep = span_ystep;
d.span_cmap = span_cmap; d.span_src = span_src;
d.spanstart = spanstart;
d.cachedheight = cachedheight;
d.cacheddistance = cacheddistance;
d.cachedxstep = cachedxstep;
d.cachedystep = cachedystep;
end

function flushSpans(d, n, y, x, count, xfrac, yfrac, xstep, ystep, cmap, src)
d.span_n = n;
d.span_y = y; d.span_x = x; d.span_count = count; d.span_xfrac = xfrac; d.span_yfrac = yfrac;
d.span_xstep = xstep; d.span_ystep = ystep; d.span_cmap = cmap; d.span_src = src;
R_FlushSpans(d);
d.span_y = []; d.span_x = []; d.span_count = []; d.span_xfrac = []; d.span_yfrac = [];
d.span_xstep = []; d.span_ystep = []; d.span_cmap = []; d.span_src = [];
end
