function A_Pain(d, actor)
%A_PAIN  The pain sound of a mobj.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.mi_painsound(d.mo_type(actor) + 1)
    S_StartSound(d, actor, d.mi_painsound(d.mo_type(actor) + 1));
end
end
