function A_PainDie(d, actor)
%A_PAINDIE  A pain elemental dies, spitting three lost souls.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
A_Fall(d, actor);
A_PainShootSkull(d, actor, mod(d.mo_angle(actor) + E.ANG90, 4294967296));
A_PainShootSkull(d, actor, mod(d.mo_angle(actor) + E.ANG180, 4294967296));
A_PainShootSkull(d, actor, mod(d.mo_angle(actor) + E.ANG270, 4294967296));
end
