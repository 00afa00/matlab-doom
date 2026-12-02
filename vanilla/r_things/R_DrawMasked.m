function R_DrawMasked(d)
%R_DRAWMASKED  Draws the sprites back to front, the masked mid textures, and the player's weapon.
% R_SortVisSprites: C pulls out the smallest scale repeatedly, the first one in the list on a
% tie, which is what a stable sort gives.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

count = d.vissprite_p;
if count > 0
    [~, order] = sort(d.vs_scale(1:count));

    % draw all vissprites back to front
    for k = 1:count
        R_DrawSprite(d, order(k));
    end
end

% render any remaining masked mid textures
for ds = d.ds_p : -1 : 1
    if d.dseg_maskedtexturecol(ds) ~= -1
        R_RenderMaskedSegRange(d, ds, d.dseg_x1(ds), d.dseg_x2(ds));
    end
end

% draw the psprites on top of everything but does not draw on side views
if d.viewangleoffset == 0
    R_DrawPlayerSprites(d);
end
end

function R_DrawSprite(d, spr)
sprx1 = d.vs_x1(spr);
sprx2 = d.vs_x2(spr);
sprscale = d.vs_scale(spr);
sprgz = d.vs_gz(spr);
sprgzt = d.vs_gzt(spr);
% The stack arrays of C, kept from sprite to sprite.
clipbot = d.clipbot;
cliptop = d.cliptop;
clipbot(sprx1 + 1 : sprx2 + 1) = -2;
cliptop(sprx1 + 1 : sprx2 + 1) = -2;

dseg_x1 = d.dseg_x1;
dseg_x2 = d.dseg_x2;
dseg_silhouette = d.dseg_silhouette;
dseg_mask = d.dseg_maskedtexturecol;
dseg_scale1 = d.dseg_scale1;
dseg_scale2 = d.dseg_scale2;

% Scan drawsegs from end to start for obscuring segs.
% The first drawseg that has a greater scale is the clip seg.
for ds = d.ds_p : -1 : 1
    x1 = dseg_x1(ds);
    x2 = dseg_x2(ds);
    silhouette = dseg_silhouette(ds);
    % determine if the drawseg obscures the sprite
    if x1 > sprx2 || x2 < sprx1 || (silhouette == 0 && dseg_mask(ds) == -1)
        % does not cover sprite
        continue;
    end

    if x1 < sprx1
        r1 = sprx1;
    else
        r1 = x1;
    end
    if x2 > sprx2
        r2 = sprx2;
    else
        r2 = x2;
    end

    s1 = dseg_scale1(ds);
    s2 = dseg_scale2(ds);
    if s1 > s2
        lowscale = s2;
        scale = s1;
    else
        lowscale = s1;
        scale = s2;
    end

    if scale < sprscale ...
            || (lowscale < sprscale && R_PointOnSegSide(d, d.vs_gx(spr), d.vs_gy(spr), d.dseg_curline(ds)) == 0)
        % masked mid texture?
        if dseg_mask(ds) ~= -1
            R_RenderMaskedSegRange(d, ds, r1, r2);
        end
        % seg is behind sprite
        continue;
    end

    % clip this piece of the sprite
    if sprgz >= d.dseg_bsilheight(ds)
        silhouette = bitand(silhouette, 2);
    end

    if sprgzt <= d.dseg_tsilheight(ds)
        silhouette = bitand(silhouette, 1);
    end

    if silhouette == 1
        % bottom sil
        p = d.dseg_sprbottomclip(ds);
        range = r1 + 1 : r2 + 1;
        m = range(clipbot(range) == -2);
        clipbot(m) = d.openings(p + m);
    elseif silhouette == 2
        % top sil
        p = d.dseg_sprtopclip(ds);
        range = r1 + 1 : r2 + 1;
        m = range(cliptop(range) == -2);
        cliptop(m) = d.openings(p + m);
    elseif silhouette == 3
        % both
        p = d.dseg_sprbottomclip(ds);
        range = r1 + 1 : r2 + 1;
        m = range(clipbot(range) == -2);
        clipbot(m) = d.openings(p + m);
        p = d.dseg_sprtopclip(ds);
        m = range(cliptop(range) == -2);
        cliptop(m) = d.openings(p + m);
    end
end

% all clipping has been performed, so draw the sprite

% check for unclipped columns
range = sprx1 + 1 : sprx2 + 1;
clipbot(range(clipbot(range) == -2)) = d.viewheight;
cliptop(range(cliptop(range) == -2)) = -1;

d.clipbot = clipbot;
d.cliptop = cliptop;
R_DrawVisSprite(d, spr, clipbot, 0, cliptop, 0);
end

function R_DrawVisSprite(d, vis, botvec, botbase, topvec, topbase)
% mfloorclip and mceilingclip are passed as in R_DrawMaskedColumn.
dc_colormap = d.vs_colormap(vis);
flags = d.vs_mobjflags(vis);
colfunc = 0;
dc_translation = 0;
if dc_colormap == -1
    % NULL colormap = shadow draw
    colfunc = 1;
elseif flags > 0 && bitand(flags, 201326592)   % MF_TRANSLATION
    colfunc = 2;
    dc_translation = floor(bitand(flags, 201326592) / 262144) - 256;
end

patch = d.vs_patch(vis);
colpos = d.spritecolpos{patch + 1};
width = numel(colpos);
xiscale = d.vs_xiscale(vis);
dc_iscale = floor(abs(xiscale) / 2 ^ d.detailshift);
dc_texturemid = d.vs_texturemid(vis);
frac = d.vs_startfrac(vis);
spryscale = d.vs_scale(vis);
sprtopscreen = d.centeryfrac - FixedMul(dc_texturemid, spryscale);

% In low detail R_DrawColumnLow doubles dc_x, as in C.
dc_x = d.vs_x1(vis);
x2 = d.vs_x2(vis);
while dc_x <= x2
    texturecolumn = floor(frac / 65536);
    if texturecolumn < 0 || texturecolumn >= width
        error('doom:R_DrawVisSprite', 'R_DrawSpriteRange: bad texturecolumn');
    end
    dc_x = R_DrawMaskedColumn(d, colpos(texturecolumn + 1), dc_x, botvec, botbase, topvec, topbase, ...
        dc_texturemid, dc_iscale, dc_colormap, colfunc, dc_translation, sprtopscreen, spryscale);
    dc_x = dc_x + 1;
    frac = frac + xiscale;
end
end

function R_DrawPlayerSprites(d)
p = d.viewplayer;
% get light level
lightnum = floor(d.sec_lightlevel(d.ss_sector(d.mo_subsector(d.pl_mo(p)))) / 16) + d.extralight;

if lightnum < 0
    d.spritelights = d.scalelight(1, :);
elseif lightnum >= 16
    d.spritelights = d.scalelight(16, :);
else
    d.spritelights = d.scalelight(lightnum + 1, :);
end

% add all active psprites
for i = 1:2
    if d.psp_state(p, i)
        R_DrawPSprite(d, p, i);
    end
end
end

function R_DrawPSprite(d, p, i)
state = d.psp_state(p, i);
sprite = d.st_sprite(state + 1);
frameflags = d.st_frame(state + 1);

% decide which patch to use
if sprite >= d.numsprites
    error('doom:R_ProjectSprite', 'R_ProjectSprite: invalid sprite number %d ', sprite);
end
fr = bitand(frameflags, 32767);
if fr >= d.spr_numframes(sprite + 1)
    error('doom:R_ProjectSprite', 'R_ProjectSprite: invalid sprite frame %d : %d ', sprite, frameflags);
end

lump = d.spr_lump(sprite + 1, fr + 1, 1);
flip = d.spr_flip(sprite + 1, fr + 1, 1) == 1;

% calculate edges of the shape
tx = d.psp_sx(p, i) - 160 * 65536;

tx = tx - d.spriteoffset(lump + 1);
pspritescale = d.pspritescale;
x1 = floor((d.centerxfrac + FixedMul(tx, pspritescale)) / 65536);

% off the right side
viewwidth = d.viewwidth;
if x1 > viewwidth
    return;
end

width = d.spritewidth(lump + 1);
tx = tx + width;
x2 = floor((d.centerxfrac + FixedMul(tx, pspritescale)) / 65536) - 1;

% off the left side
if x2 < 0
    return;
end

% store information in a vissprite
vis = 130;
d.vs_mobjflags(vis) = 0;
d.vs_texturemid(vis) = 100 * 65536 + 32768 - (d.psp_sy(p, i) - d.spritetopoffset(lump + 1));
if x1 < 0
    visx1 = 0;
else
    visx1 = x1;
end
d.vs_x1(vis) = visx1;
if x2 >= viewwidth
    d.vs_x2(vis) = viewwidth - 1;
else
    d.vs_x2(vis) = x2;
end
d.vs_scale(vis) = pspritescale * 2 ^ d.detailshift;

if flip
    xiscale = -d.pspriteiscale;
    startfrac = width - 1;
else
    xiscale = d.pspriteiscale;
    startfrac = 0;
end
d.vs_xiscale(vis) = xiscale;

if visx1 > x1
    startfrac = startfrac + xiscale * (visx1 - x1);
end
d.vs_startfrac(vis) = startfrac;

d.vs_patch(vis) = lump;

invis = d.pl_powers(p, d.E.pw_invisibility + 1);
if invis > 4 * 32 || bitand(mod(invis, 4294967296), 8)
    % shadow draw
    d.vs_colormap(vis) = -1;
elseif d.fixedcolormap
    % fixed color
    d.vs_colormap(vis) = d.fixedcolormap;
elseif frameflags >= 32768                  % FF_FULLBRIGHT
    % full bright
    d.vs_colormap(vis) = 0;
else
    % local light
    d.vs_colormap(vis) = d.spritelights(48);
end

% clip to screen bounds: mfloorclip = screenheightarray, mceilingclip = negonearray
R_DrawVisSprite(d, vis, d.openings, 320, d.openings, 0);
end
