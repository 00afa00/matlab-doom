function R_RenderMaskedSegRange(d, ds, x1, x2)
%R_RENDERMASKEDSEGRANGE  Draw part of a masked mid texture. ds is a drawseg's number.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

curline = d.dseg_curline(ds);
d.curline = curline;
frontsector = d.seg_frontsector(curline);
backsector = d.seg_backsector(curline);
d.frontsector = frontsector;
d.backsector = backsector;
sidedef = d.seg_sidedef(curline);
texnum = d.texturetranslation(d.sd_midtexture(sidedef) + 1);

% Calculate light table: different tables for horizontal / vertical / diagonal.
lightnum = floor(d.sec_lightlevel(frontsector) / 16) + d.extralight;

v1 = d.seg_v1(curline);
v2 = d.seg_v2(curline);
if d.vy(v1) == d.vy(v2)
    lightnum = lightnum - 1;
elseif d.vx(v1) == d.vx(v2)
    lightnum = lightnum + 1;
end

if lightnum < 0
    walllights = d.scalelight(1, :);
elseif lightnum >= 16
    walllights = d.scalelight(16, :);
else
    walllights = d.scalelight(lightnum + 1, :);
end
d.walllights = walllights;

maskedtexturecol = d.dseg_maskedtexturecol(ds);

rw_scalestep = d.dseg_scalestep(ds);
d.rw_scalestep = rw_scalestep;
spryscale = wrap32(d.dseg_scale1(ds) + (x1 - d.dseg_x1(ds)) * rw_scalestep);
mfloorclip = d.dseg_sprbottomclip(ds);
mceilingclip = d.dseg_sprtopclip(ds);

% find positioning
viewz = d.viewz;
if bitand(d.ln_flags(d.seg_linedef(curline)), 16)   % ML_DONTPEGBOTTOM
    dc_texturemid = max(d.sec_floorheight(frontsector), d.sec_floorheight(backsector));
    dc_texturemid = dc_texturemid + d.textureheight(texnum + 1) - viewz;
else
    dc_texturemid = min(d.sec_ceilingheight(frontsector), d.sec_ceilingheight(backsector));
    dc_texturemid = dc_texturemid - viewz;
end
dc_texturemid = dc_texturemid + d.sd_rowoffset(sidedef);

fixedcolormap = d.fixedcolormap;
dc_colormap = fixedcolormap;
centeryfrac = d.centeryfrac;
openings = d.openings;
d.openings = [];
w = d.texturewidthmask(texnum + 1) + 1;
colpos = d.texturecolpos{texnum + 1};

% draw the columns. In low detail R_DrawColumnLow doubles dc_x, as in C.
dc_x = x1;
while dc_x <= x2
    % calculate lighting
    c = openings(maskedtexturecol + dc_x + 1);
    if c ~= 32767
        if ~fixedcolormap
            index = floor(spryscale / 4096);

            if index >= 48 || index < 0
                index = 47;
            end

            dc_colormap = walllights(index + 1);
        end

        sprtopscreen = centeryfrac - FixedMul(dc_texturemid, spryscale);
        if spryscale > 0
            dc_iscale = floor(4294967295 / spryscale);
        else
            dc_iscale = floor(4294967295 / (spryscale + 4294967296));
        end

        % draw the texture
        col = colpos(c - w * floor(c / w) + 1) - 3;

        dc_x2 = R_DrawMaskedColumn(d, col, dc_x, openings, mfloorclip, openings, mceilingclip, ...
            dc_texturemid, dc_iscale, dc_colormap, 0, 0, sprtopscreen, spryscale);
        dc_x = dc_x2;
        openings(maskedtexturecol + dc_x + 1) = 32767;
    end
    spryscale = spryscale + rw_scalestep;
    if spryscale >= 2147483648 || spryscale < -2147483648
        spryscale = mod(spryscale + 2147483648, 4294967296) - 2147483648;
    end
    dc_x = dc_x + 1;
end
d.openings = openings;
end
