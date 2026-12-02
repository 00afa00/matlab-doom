function R_ClearPlanes(d)
%R_CLEARPLANES  At beginning of frame.
% opening / clipping determination

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

viewwidth = d.viewwidth;
d.floorclip(1:viewwidth) = d.viewheight;
d.ceilingclip(1:viewwidth) = -1;

d.lastvisplane = 0;
% openings: negonearray and screenheightarray come first.
d.lastopening = 640;

% texture calculation
d.cachedheight(:) = 0;

% left to right mapping
angle = floor(mod(d.viewangle - 1073741824, 4294967296) / 524288);

% scale will be unit scale at SCREENWIDTH/2 distance
d.basexscale = FixedDiv(d.finecosine(angle + 1), d.centerxfrac);
d.baseyscale = -FixedDiv(d.finesine(angle + 1), d.centerxfrac);
end
