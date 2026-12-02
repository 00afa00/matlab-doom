function A_BabyMetal(d, mo)
%A_BABYMETAL  An arachnotron's footstep.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

S_StartSound(d, mo, d.E.sfx_bspwlk);
A_Chase(d, mo);
end
