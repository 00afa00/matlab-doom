function R_ExecuteSetViewSize(d)
%R_EXECUTESETVIEWSIZE  Build everything that depends on the size of the view.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.setsizeneeded = false;

if d.setblocks == 11
    d.scaledviewwidth = 320;
    d.viewheight = 200;
else
    d.scaledviewwidth = d.setblocks * 32;
    d.viewheight = floor(fix(d.setblocks * 168 / 10) / 8) * 8;
end

d.detailshift = d.setdetail;
d.viewwidth = floor(d.scaledviewwidth / 2 ^ d.detailshift);

d.centery = fix(d.viewheight / 2);
d.centerx = fix(d.viewwidth / 2);
d.centerxfrac = d.centerx * 65536;
d.centeryfrac = d.centery * 65536;
d.projection = d.centerxfrac;

R_InitBuffer(d, d.scaledviewwidth, d.viewheight);

R_InitTextureMapping(d);

% psprite scales
d.pspritescale = fix(65536 * d.viewwidth / 320);
d.pspriteiscale = fix(65536 * 320 / d.viewwidth);

% thing clipping: screenheightarray has pointer 320 in openings.
d.openings(321 : 320 + d.viewwidth) = d.viewheight;

% planes
for i = 0 : d.viewheight - 1
    dy = (i - fix(d.viewheight / 2)) * 65536 + 32768;
    dy = abs(dy);
    d.yslope(i + 1) = FixedDiv(fix(d.viewwidth * 2 ^ d.detailshift / 2) * 65536, dy);
end

for i = 0 : d.viewwidth - 1
    cosadj = abs(d.finecosine(floor(d.xtoviewangle(i + 1) / 524288) + 1));
    d.distscale(i + 1) = FixedDiv(65536, cosadj);
end

% Calculate the light levels to use for each level / scale combination.
sl = zeros(16, 48);
for i = 0:15
    startmap = fix(((16 - 1 - i) * 2) * 32 / 16);
    for j = 0:47
        level = startmap - fix(fix(j * 320 / (d.viewwidth * 2 ^ d.detailshift)) / 2);
        if level < 0
            level = 0;
        end
        if level >= 32
            level = 32 - 1;
        end
        sl(i + 1, j + 1) = level * 256;
    end
end
d.scalelight = sl;
end

function R_InitTextureMapping(d)
ft = d.finetangent;
viewwidth = d.viewwidth;
centerxfrac = d.centerxfrac;
% Use the tangent table to generate viewangletox: the next greatest x after the view angle.
% Calc focallength so FIELDOFVIEW angles covers SCREENWIDTH.
focallength = FixedDiv(centerxfrac, ft(2048 + 1024 + 1));
v2x = zeros(4096, 1);
for i = 1:4096
    if ft(i) > 131072
        t = -1;
    elseif ft(i) < -131072
        t = viewwidth + 1;
    else
        t = FixedMul(ft(i), focallength);
        t = floor((centerxfrac - t + 65535) / 65536);
        if t < -1
            t = -1;
        elseif t > viewwidth + 1
            t = viewwidth + 1;
        end
    end
    v2x(i) = t;
end

% Scan viewangletox to generate xtoviewangle: the smallest view angle that maps to x.
x2v = zeros(321, 1);
for x = 0:viewwidth
    i = 0;
    while v2x(i + 1) > x
        i = i + 1;
    end
    x2v(x + 1) = mod(i * 524288 - 1073741824, 4294967296);
end

% Take out the fencepost cases from viewangletox.
v2x(v2x == -1) = 0;
v2x(v2x == viewwidth + 1) = viewwidth;
d.viewangletox = v2x;
d.xtoviewangle = x2v;
d.clipangle = x2v(1);
end
