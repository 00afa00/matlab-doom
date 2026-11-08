function G_DoNewGame(d)
%G_DONEWGAME  Start the game asked for.
d.demoplayback = false;
d.netdemo = false;
d.netgame = false;
d.deathmatch = 0;
d.playeringame(2:4) = false;
d.respawnparm = false;
d.fastparm = false;
d.nomonsters = false;
d.consoleplayer = 1;
G_InitNew(d, d.d_skill, d.d_episode, d.d_map);
d.gameaction = d.E.ga_nothing;
end
