function eaten = F_CastResponder(d, ev)
%F_CASTRESPONDER  A key kills the monster on show.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ev.type ~= d.E.ev_keydown
    eaten = false;
    return;
end
eaten = true;
if d.castdeath
    return;                                 % already in dying frames
end

% go into death frame
type = d.castorder{d.castnum + 1, 2} + 1;
d.castdeath = true;
d.caststate = d.mi_deathstate(type);
d.casttics = d.st_tics(d.caststate + 1);
d.castframes = 0;
d.castattacking = false;
if d.mi_deathsound(type)
    S_StartSound(d, 0, d.mi_deathsound(type));
end
end
