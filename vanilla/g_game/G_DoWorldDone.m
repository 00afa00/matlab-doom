function G_DoWorldDone(d)
%G_DOWORLDDONE  Go on to the next level.
d.gamestate = d.E.GS_LEVEL;
d.gamemap = d.wminfo.next + 1;
G_DoLoadLevel(d);
d.gameaction = d.E.ga_nothing;
d.viewactive = true;
end
