function dc_x = R_DrawMaskedColumn(d, column, dc_x, botvec, botbase, topvec, topbase, ...
    dc_texturemid, dc_iscale, dc_colormap, colfunc, dc_translation, sprtopscreen, spryscale)
%R_DRAWMASKEDCOLUMN  Used for sprites and masked mid textures. column is an offset in d.rpool.
%   mfloorclip[x] is botvec(botbase + x + 1) and mceilingclip[x] is topvec(topbase + x + 1).
%   colfunc: 0 R_DrawColumn or R_DrawColumnLow, 1 R_DrawFuzzColumn, 2 R_DrawTranslatedColumn.
%   Returns dc_x, because R_DrawColumnLow changes it in C.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

pool = d.rpool;
centery = d.centery;
topdelta = double(pool(column + 1));
secondpost = false;
while topdelta ~= 255
    len = double(pool(column + 2));
    % calculate unclipped screen coordinates for post
    topscreen = sprtopscreen + spryscale * topdelta;
    if topscreen >= 2147483648 || topscreen < -2147483648
        topscreen = mod(topscreen + 2147483648, 4294967296) - 2147483648;
    end
    bottomscreen = topscreen + spryscale * len;
    if bottomscreen >= 2147483648 || bottomscreen < -2147483648
        bottomscreen = mod(bottomscreen + 2147483648, 4294967296) - 2147483648;
    end

    dc_yl = topscreen + 65535;
    if dc_yl >= 2147483648, dc_yl = dc_yl - 4294967296; end
    dc_yl = floor(dc_yl / 65536);
    dc_yh = bottomscreen - 1;
    if dc_yh < -2147483648, dc_yh = dc_yh + 4294967296; end
    dc_yh = floor(dc_yh / 65536);

    clip = botvec(botbase + dc_x + 1);
    if dc_yh >= clip
        dc_yh = clip - 1;
    end
    clip = topvec(topbase + dc_x + 1);
    if dc_yl <= clip
        dc_yl = clip + 1;
    end

    if dc_yl <= dc_yh
        source = column + 3;
        texturemid = dc_texturemid - topdelta * 65536;
        % Drawn by either R_DrawColumn or (SHADOW) R_DrawFuzzColumn.
        if colfunc == 0
            if dc_x >= 320 || dc_yl < 0 || dc_yh >= 200
                error('doom:R_DrawColumn', 'R_DrawColumn: %d to %d at %d', dc_yl, dc_yh, dc_x);
            end
            n = d.col_n + 1;
            d.col_n = n;
            if d.detailshift
                dc_x = dc_x * 2;
                d.col_x2(n) = d.columnofs(dc_x + 2);
                if d.track_ub && secondpost
                    % For vd_framecompare: a second post, doubled twice, with its clip from
                    % past the sprite. In C those are uninitialized stack arrays. Any row may differ.
                    x = d.columnofs(dc_x + 1);
                    d.ub_ind = [d.ub_ind; (x * 200 + (1:200)'); ((x + 1) * 200 + (1:200)')];
                end
                secondpost = true;
            end
            d.col_x(n) = d.columnofs(dc_x + 1);
            d.col_yl(n) = dc_yl;
            d.col_yh(n) = dc_yh;
            d.col_frac(n) = texturemid + (dc_yl - centery) * dc_iscale;
            d.col_iscale(n) = dc_iscale;
            d.col_src(n) = source;
            d.col_cmap(n) = dc_colormap;
        elseif colfunc == 1
            R_DrawFuzzColumn(d, dc_x, dc_yl, dc_yh);
        else
            R_DrawTranslatedColumn(d, dc_x, dc_yl, dc_yh, texturemid, dc_iscale, source, ...
                dc_colormap, dc_translation);
        end
    end
    column = column + len + 4;
    topdelta = double(pool(column + 1));
end
end
