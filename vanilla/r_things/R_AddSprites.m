function R_AddSprites(d, sec)
%R_ADDSPRITES  During BSP traversal, this adds sprites by sector.
% BSP is traversed by subsector. A sector might have been split into several subsectors
% during BSP building. Thus we check whether its already added.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

validcount = d.validcount;
if d.sec_validcount(sec) == validcount
    return;
end

% Well, now it will be done.
d.sec_validcount(sec) = validcount;

lightnum = floor(d.sec_lightlevel(sec) / 16) + d.extralight;

if lightnum < 0
    d.spritelights = d.scalelight(1, :);
elseif lightnum >= 16
    d.spritelights = d.scalelight(16, :);
else
    d.spritelights = d.scalelight(lightnum + 1, :);
end

% Handle all things in sector.
thing = d.sec_thinglist(sec);
while thing > 0
    R_ProjectSprite(d, thing);
    thing = d.mo_snext(thing);
end
end

function R_ProjectSprite(d, thing)
% Generates a vissprite for a thing if it might be visible.
thingx = d.mo_x(thing);
thingy = d.mo_y(thing);
viewcos = d.viewcos;
viewsin = d.viewsin;

% transform the origin point
tr_x = wrap32(thingx - d.viewx);
tr_y = wrap32(thingy - d.viewy);

gxt = FixedMul(tr_x, viewcos);
gyt = -FixedMul(tr_y, viewsin);

tz = wrap32(gxt - gyt);

% thing is behind view plane?
if tz < 262144                              % MINZ
    return;
end

xscale = FixedDiv(d.projection, tz);

gxt = -FixedMul(tr_x, viewsin);
gyt = FixedMul(tr_y, viewcos);
tx = -wrap32(gyt + gxt);

% too far off the side?
if abs(tx) > wrap32(tz * 4)
    return;
end

% decide which patch to use for sprite relative to player
sprite = d.mo_sprite(thing);
if sprite >= d.numsprites
    error('doom:R_ProjectSprite', 'R_ProjectSprite: invalid sprite number %d ', sprite);
end
frameflags = d.mo_frame(thing);
fr = bitand(frameflags, 32767);
if fr >= d.spr_numframes(sprite + 1)
    error('doom:R_ProjectSprite', 'R_ProjectSprite: invalid sprite frame %d : %d ', sprite, frameflags);
end

if d.spr_rotate(sprite + 1, fr + 1) == 1
    % choose a different rotation based on player view
    ang = R_PointToAngle(d, thingx, thingy);
    rot = floor(mod(ang - d.mo_angle(thing) + 2415919104, 4294967296) / 536870912);
else
    % use single rotation for all views
    rot = 0;
end
lump = d.spr_lump(sprite + 1, fr + 1, rot + 1);
flip = d.spr_flip(sprite + 1, fr + 1, rot + 1) == 1;

% calculate edges of the shape
centerxfrac = d.centerxfrac;
viewwidth = d.viewwidth;
tx = wrap32(tx - d.spriteoffset(lump + 1));
x1 = floor(wrap32(centerxfrac + FixedMul(tx, xscale)) / 65536);

% off the right side?
if x1 > viewwidth
    return;
end

width = d.spritewidth(lump + 1);
tx = wrap32(tx + width);
x2 = floor(wrap32(centerxfrac + FixedMul(tx, xscale)) / 65536) - 1;

% off the left side
if x2 < 0
    return;
end

% store information in a vissprite (R_NewVisSprite)
if d.vissprite_p == 128
    vis = 129;                              % the overflow sprite
else
    vis = d.vissprite_p + 1;
    d.vissprite_p = vis;
end
flags = d.mo_flags(thing);
detailshift = d.detailshift;
thingz = d.mo_z(thing);
d.vs_mobjflags(vis) = flags;
d.vs_scale(vis) = wrap32(xscale * 2 ^ detailshift);
d.vs_gx(vis) = thingx;
d.vs_gy(vis) = thingy;
d.vs_gz(vis) = thingz;
gzt = wrap32(thingz + d.spritetopoffset(lump + 1));
d.vs_gzt(vis) = gzt;
d.vs_texturemid(vis) = wrap32(gzt - d.viewz);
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
iscale = FixedDiv(65536, xscale);

if flip
    startfrac = width - 1;
    xiscale = -iscale;
else
    startfrac = 0;
    xiscale = iscale;
end
d.vs_xiscale(vis) = xiscale;

if visx1 > x1
    startfrac = startfrac + xiscale * (visx1 - x1);
end
d.vs_startfrac(vis) = startfrac;
d.vs_patch(vis) = lump;

% get light level
if bitand(flags, 262144)                    % MF_SHADOW
    % shadow draw
    d.vs_colormap(vis) = -1;
elseif d.fixedcolormap
    % fixed map
    d.vs_colormap(vis) = d.fixedcolormap;
elseif frameflags >= 32768                  % FF_FULLBRIGHT
    % full bright
    d.vs_colormap(vis) = 0;
else
    % diminished light
    index = floor(xscale / 2 ^ (12 - detailshift));

    if index >= 48
        index = 47;
    end

    d.vs_colormap(vis) = d.spritelights(index + 1);
end
end
