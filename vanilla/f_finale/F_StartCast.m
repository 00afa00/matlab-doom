function F_StartCast(d)
%F_STARTCAST  Final DOOM 2 animation.
d.castorder = F_CastOrder(d);
d.wipegamestate = -1;                       % force a screen wipe
d.castnum = 0;
d.caststate = d.mi_seestate(d.castorder{d.castnum + 1, 2} + 1);
d.casttics = d.st_tics(d.caststate + 1);
d.castdeath = false;
d.finalestage = 2;
d.castframes = 0;
d.castonmelee = 0;
d.castattacking = false;
S_ChangeMusic(d, d.E.mus_evil, true);
end
