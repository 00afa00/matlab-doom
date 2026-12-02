function M_EndGame(d, choice) %#ok<INUSD>
%M_ENDGAME  Selected from the options.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.usergame
    S_StartSound(d, 0, d.E.sfx_oof);
    return;
end
if d.netgame
    M_StartMessage(d, sprintf('you can''t end a netgame!\n\npress a key.'), [], false);
    return;
end
M_StartMessage(d, sprintf('are you sure you want to end the game?\n\npress y or n.'), @M_EndGameResponse, true);
end
