function A_SkelWhoosh(d, actor)
%A_SKELWHOOSH  A revenant swings.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.mo_target(actor) == 0
    return;
end
A_FaceTarget(d, actor);
S_StartSound(d, actor, d.E.sfx_skeswg);
end
