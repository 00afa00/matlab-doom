function D_CheckNetGame(d)
%D_CHECKNETGAME  Single player: one node, player one, one tic per tic.
d.consoleplayer = 1;
d.displayplayer = 1;
d.netgame = false;
fprintf('startskill %d  deathmatch: %d  startmap: %d  startepisode: %d\n', ...
    d.startskill, d.deathmatch, d.startmap, d.startepisode);
d.ticdup = 1;
d.playeringame(1) = true;
fprintf('player %d of %d (%d nodes)\n', d.consoleplayer, 1, 1);
end
