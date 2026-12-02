function R_RenderPlayerView(d, p)
%R_RENDERPLAYERVIEW  Draw the 3D view of player p into d.scr0, as seen at this moment.
%   Drawing is queued in order, and written to the screen in R_FlushColumns and R_FlushSpans.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

R_SetupFrame(d, p);

% Clear buffers.
% R_ClearClipSegs
d.solid_first(1) = -2147483647;
d.solid_last(1) = -1;
d.solid_first(2) = d.viewwidth;
d.solid_last(2) = 2147483647;
d.newend = 2;
% R_ClearDrawSegs
d.ds_p = 0;
R_ClearPlanes(d);
% R_ClearSprites
d.vissprite_p = 0;

% check for new console commands.
NetUpdate(d);

% The head node is the last node output.
R_RenderBSPNode(d, d.numnodes - 1);
R_FlushColumns(d);

% Check for new console commands.
NetUpdate(d);

R_DrawPlanes(d);

% Check for new console commands.
NetUpdate(d);

R_DrawMasked(d);
R_FlushColumns(d);

% Check for new console commands.
NetUpdate(d);
end

function R_SetupFrame(d, p)
mo = d.pl_mo(p);
d.viewplayer = p;
d.viewx = d.mo_x(mo);
d.viewy = d.mo_y(mo);
d.viewangle = mod(d.mo_angle(mo) + d.viewangleoffset, 4294967296);
d.extralight = d.pl_extralight(p);

d.viewz = d.pl_viewz(p);

fine = floor(d.viewangle / 524288);
d.viewsin = d.finesine(fine + 1);
d.viewcos = d.finecosine(fine + 1);

d.sscount = 0;

if d.pl_fixedcolormap(p)
    d.fixedcolormap = d.pl_fixedcolormap(p) * 256;
    d.walllights = repmat(d.fixedcolormap, 1, 48);
    d.scalelightfixed = d.walllights;
else
    d.fixedcolormap = 0;
end

d.framecount = d.framecount + 1;
d.validcount = d.validcount + 1;
end
