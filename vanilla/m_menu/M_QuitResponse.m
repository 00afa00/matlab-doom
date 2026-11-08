function M_QuitResponse(d, ch)
%M_QUITRESPONSE  The answer to the quit question.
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
