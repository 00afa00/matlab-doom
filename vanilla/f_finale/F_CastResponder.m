function eaten = F_CastResponder(d, ev)
%F_CASTRESPONDER  A key kills the monster on show.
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
