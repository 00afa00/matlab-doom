function G_WorldDone(d)
%G_WORLDDONE  The intermission is over.
d.gameaction = d.E.ga_worlddone;

if d.secretexit
    d.pl_didsecret(d.consoleplayer) = 1;
end

if strcmp(d.gamemode, 'commercial')
    switch d.gamemap
        case {15, 31}
            if d.secretexit
                F_StartFinale(d);
            end
        case {6, 11, 20, 30}
            F_StartFinale(d);
    end
end
end
