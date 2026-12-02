function A_Fall(d, actor)
%A_FALL  The actor is on the ground, it can be walked over.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.mo_flags(actor) = d.mo_flags(actor) - bitand(d.mo_flags(actor), d.E.MF_SOLID);

% So change this if corpse objects are meant to be obstacles.
end
