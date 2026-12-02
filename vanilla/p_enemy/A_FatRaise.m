function A_FatRaise(d, actor)
%A_FATRAISE  A mancubus raises its arms.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

A_FaceTarget(d, actor);
S_StartSound(d, actor, d.E.sfx_manatk);
end
