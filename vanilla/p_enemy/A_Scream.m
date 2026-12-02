function A_Scream(d, actor)
%A_SCREAM  The death sound of a mobj.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
deathsound = d.mi_deathsound(d.mo_type(actor) + 1);

switch deathsound
    case 0
        return;

    case {E.sfx_podth1, E.sfx_podth2, E.sfx_podth3}
        sound = E.sfx_podth1 + mod(P_Random(d), 3);

    case {E.sfx_bgdth1, E.sfx_bgdth2}
        sound = E.sfx_bgdth1 + mod(P_Random(d), 2);

    otherwise
        sound = deathsound;
end

% Check for bosses.
if d.mo_type(actor) == E.MT_SPIDER || d.mo_type(actor) == E.MT_CYBORG
    % full volume
    S_StartSound(d, 0, sound);
else
    S_StartSound(d, actor, sound);
end
end
