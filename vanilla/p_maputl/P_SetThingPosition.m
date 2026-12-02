function P_SetThingPosition(d, thing)
%P_SETTHINGPOSITION  Links a thing into both a block and a subsector based on its x y.
%   Sets the thing's subsector properly.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
% link into subsector
ss = R_PointInSubsector(d, d.mo_x(thing), d.mo_y(thing));
d.mo_subsector(thing) = ss;
if bitand(d.mo_flags(thing), E.MF_NOSECTOR) == 0
    % invisible things don't go into the sector links
    sec = d.ss_sector(ss);
    d.mo_sprev(thing) = 0;
    d.mo_snext(thing) = d.sec_thinglist(sec);
    if d.sec_thinglist(sec) > 0
        d.mo_sprev(d.sec_thinglist(sec)) = thing;
    end
    d.sec_thinglist(sec) = thing;
end
% link into blockmap
if bitand(d.mo_flags(thing), E.MF_NOBLOCKMAP) == 0
    % inert things don't need to be in blockmap
    blockx = floor(wrap32(d.mo_x(thing) - d.bmaporgx) / 8388608);
    blocky = floor(wrap32(d.mo_y(thing) - d.bmaporgy) / 8388608);
    if blockx >= 0 && blockx < d.bmapwidth && blocky >= 0 && blocky < d.bmapheight
        link = blocky * d.bmapwidth + blockx + 1;
        d.mo_bprev(thing) = 0;
        d.mo_bnext(thing) = d.blocklinks(link);
        if d.blocklinks(link) > 0
            d.mo_bprev(d.blocklinks(link)) = thing;
        end
        d.blocklinks(link) = thing;
    else
        % thing is off the map
        d.mo_bprev(thing) = 0;
        d.mo_bnext(thing) = 0;
    end
end
end
