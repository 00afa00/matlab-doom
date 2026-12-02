function A_PlayerScream(d, mo)
%A_PLAYERSCREAM  A player's death sound.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% Default death sound.
sound = E.sfx_pldeth;

if strcmp(d.gamemode, 'commercial') && d.mo_health(mo) < -50
    % IF THE PLAYER DIES LESS THAN -50% WITHOUT GIBBING
    sound = E.sfx_pdiehi;
end

S_StartSound(d, mo, sound);
end
