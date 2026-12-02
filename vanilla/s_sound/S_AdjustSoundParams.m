function [rc, vol, sep, pitch] = S_AdjustSoundParams(d, listener, source, vol, sep, pitch)
%S_ADJUSTSOUNDPARAMS  Changes volume and separation for the distance. rc 0 means not audible.
%   vol, sep and pitch are C's int pointers: they come back unchanged where C leaves them.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

S_CLIPPING_DIST = 78643200;     % 1200 * 0x10000
S_CLOSE_DIST = 10485760;        % 160 * 0x10000
S_ATTENUATOR = 1040;            % (S_CLIPPING_DIST - S_CLOSE_DIST) >> FRACBITS
S_STEREO_SWING = 6291456;       % 96 * 0x10000

lx = d.mo_x(listener);
ly = d.mo_y(listener);
[sx, sy] = S_OriginXY(d, source);

% Calculate the distance to sound origin and clip it if necessary. C's abs of the
% lowest int is itself.
adx = abs(wrap32(lx - sx));
if adx == 2147483648, adx = -2147483648; end
ady = abs(wrap32(ly - sy));
if ady == 2147483648, ady = -2147483648; end

% From _GG1_ p.428. Approximate euclidean distance fast.
if adx < ady
    least = adx;
else
    least = ady;
end
approx_dist = wrap32(adx + ady - floor(least / 2));

if d.gamemap ~= 8 && approx_dist > S_CLIPPING_DIST
    rc = false;
    return;
end

% Angle of source to listener. This also moves the view point, as in C.
angle = R_PointToAngle2(d, lx, ly, sx, sy);

la = d.mo_angle(listener);
if angle > la
    angle = angle - la;
else
    angle = mod(angle + (4294967295 - la), 4294967296);
end

angle = floor(angle / 524288);

% Stereo separation.
sep = 128 - floor(FixedMul(S_STEREO_SWING, d.finesine(angle + 1)) / 65536);

% Volume calculation.
if approx_dist < S_CLOSE_DIST
    vol = d.snd_SfxVolume;
elseif d.gamemap == 8
    if approx_dist > S_CLIPPING_DIST
        approx_dist = S_CLIPPING_DIST;
    end

    vol = 15 + fix((d.snd_SfxVolume - 15) * floor((S_CLIPPING_DIST - approx_dist) / 65536) / S_ATTENUATOR);
else
    % Distance effect.
    vol = fix(d.snd_SfxVolume * floor((S_CLIPPING_DIST - approx_dist) / 65536) / S_ATTENUATOR);
end

rc = vol > 0;
end
