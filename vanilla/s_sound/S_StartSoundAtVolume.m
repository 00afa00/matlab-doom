function S_StartSoundAtVolume(d, origin, sfx_id, volume)
%S_STARTSOUNDATVOLUME  Starts a sound from an origin. Whether this reaches M_Random is exact.
%   An origin is a mobj id, minus a sector id, S_ButtonOrigin(i), or 0 for none.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% Check for bogus sound number.
if sfx_id < 1 || sfx_id > E.NUMSFX
    I_Error('Bad sfx #: %d', sfx_id);
end

% Initialize sound parameters.
if d.sfx_link(sfx_id + 1)
    pitch = d.sfx_pitch(sfx_id + 1);
    priority = d.sfx_priority(sfx_id + 1);
    volume = volume + d.sfx_volume(sfx_id + 1);

    if volume < 1
        return;
    end

    if volume > d.snd_SfxVolume
        volume = d.snd_SfxVolume;
    end
else
    pitch = 128;
    priority = 64;
end

% Check to see if it is audible, and if not, modify the params.
listener = d.pl_mo(d.consoleplayer);
if origin ~= 0 && origin ~= listener
    [rc, volume, sep, pitch] = S_AdjustSoundParams(d, listener, origin, volume, 128, pitch);

    [x, y] = S_OriginXY(d, origin);
    if x == d.mo_x(listener) && y == d.mo_y(listener)
        sep = 128;
    end

    if ~rc
        return;
    end
else
    sep = 128;
end

% Hacks to vary the sfx pitches.
if sfx_id >= E.sfx_sawup && sfx_id <= E.sfx_sawhit
    pitch = pitch + 8 - bitand(M_Random(d), 15);

    if pitch < 0
        pitch = 0;
    elseif pitch > 255
        pitch = 255;
    end
elseif sfx_id ~= E.sfx_itemup && sfx_id ~= E.sfx_tink
    pitch = pitch + 16 - bitand(M_Random(d), 31);

    if pitch < 0
        pitch = 0;
    elseif pitch > 255
        pitch = 255;
    end
end

% Kill old sound.
S_StopSound(d, origin);

% Try to find a channel.
cnum = S_getChannel(d, origin, sfx_id);

if cnum < 0
    return;
end

% Get lumpnum if necessary.
if d.sfx_lumpnum(sfx_id + 1) < 0
    d.sfx_lumpnum(sfx_id + 1) = I_GetSfxLumpNum(d, sfx_id);
end

% Increase the usefulness.
u = d.sfx_usefulness(sfx_id + 1);
d.sfx_usefulness(sfx_id + 1) = u + 1;
if u < 0
    d.sfx_usefulness(sfx_id + 1) = 1;
end

% Assigns the handle to one of the channels in the mix/output buffer.
d.ch_handle(cnum) = I_StartSound(d, sfx_id, volume, sep, pitch, priority);
end

function cnum = S_getChannel(d, origin, sfx_id)
% If none available, returns -1. Otherwise the channel, 1 to numChannels.
n = d.numChannels;
cnum = 1;
while cnum <= n
    if ~d.ch_sfx(cnum)
        break;
    elseif origin ~= 0 && d.ch_origin(cnum) == origin
        S_StopChannel(d, cnum);
        break;
    end
    cnum = cnum + 1;
end

% None available.
if cnum > n
    % Look for lower priority.
    cnum = 1;
    while cnum <= n
        if d.sfx_priority(d.ch_sfx(cnum) + 1) >= d.sfx_priority(sfx_id + 1)
            break;
        end
        cnum = cnum + 1;
    end

    if cnum > n
        % No lower priority. Sorry, Charlie.
        cnum = -1;
        return;
    else
        % Otherwise, kick out lower priority.
        S_StopChannel(d, cnum);
    end
end

% Channel is decided to be cnum.
d.ch_sfx(cnum) = sfx_id;
d.ch_origin(cnum) = origin;
end
