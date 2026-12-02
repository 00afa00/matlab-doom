function AM_minOutWindowScale(d)
%AM_MINOUTWINDOWSCALE  Set the window scale to the maximum size.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.scale_mtof = d.min_scale_mtof;
d.scale_ftom = FixedDiv(65536, d.scale_mtof);
AM_activateNewScale(d);
end
