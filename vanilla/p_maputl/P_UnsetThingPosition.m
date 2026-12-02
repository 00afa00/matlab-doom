function P_UnsetThingPosition(d, thing)
%P_UNSETTHINGPOSITION  Unlinks a thing from block map and sectors.
%   On each position change, BLOCKMAP and other lookups maintaining lists of things
%   inside these structures need to be updated.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if bitand(d.mo_flags(thing), E.MF_NOSECTOR) == 0
    % inert things don't need to be in blockmap?
    % unlink from subsector
    if d.mo_snext(thing) > 0
        d.mo_sprev(d.mo_snext(thing)) = d.mo_sprev(thing);
    end
    if d.mo_sprev(thing) > 0
        d.mo_snext(d.mo_sprev(thing)) = d.mo_snext(thing);
    else
        d.sec_thinglist(d.ss_sector(d.mo_subsector(thing))) = d.mo_snext(thing);
    end
end
if bitand(d.mo_flags(thing), E.MF_NOBLOCKMAP) == 0
    % inert things don't need to be in blockmap
    % unlink from block map
    if d.mo_bnext(thing) > 0
        d.mo_bprev(d.mo_bnext(thing)) = d.mo_bprev(thing);
    end
    if d.mo_bprev(thing) > 0
        d.mo_bnext(d.mo_bprev(thing)) = d.mo_bnext(thing);
    else
        blockx = floor(wrap32(d.mo_x(thing) - d.bmaporgx) / 8388608);
        blocky = floor(wrap32(d.mo_y(thing) - d.bmaporgy) / 8388608);
        if blockx >= 0 && blockx < d.bmapwidth && blocky >= 0 && blocky < d.bmapheight
            d.blocklinks(blocky * d.bmapwidth + blockx + 1) = d.mo_bnext(thing);
        end
    end
end
end
