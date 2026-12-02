function M_QuitResponse(d, ch)
%M_QUITRESPONSE  The answer to the quit question.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ch ~= double('y')
    return;
end
E = d.E;
if ~d.netgame
    k = bitand(floor(d.gametic / 4), 7) + 1;
    if strcmp(d.gamemode, 'commercial')
        s = [E.sfx_vilact, E.sfx_getpow, E.sfx_boscub, E.sfx_slop, E.sfx_skeswg, E.sfx_kntdth, E.sfx_bspact, E.sfx_sgtatk];
    else
        s = [E.sfx_pldeth, E.sfx_dmpain, E.sfx_popain, E.sfx_slop, E.sfx_telept, E.sfx_posit1, E.sfx_posit3, E.sfx_sgtatk];
    end
    S_StartSound(d, 0, s(k));
    I_WaitVBL(d, 105);
end
I_Quit(d);
end
