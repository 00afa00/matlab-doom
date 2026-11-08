function P_Ticker(d)
%P_TICKER  One tic of the game world.
if d.paused, return; end
% Pause if in the menu and at least one tic has been run.
if ~d.netgame && d.menuactive && ~d.demoplayback && d.pl_viewz(d.consoleplayer) ~= 1
    return;
end
for i = 1:4
    if d.playeringame(i), P_PlayerThink(d, i); end
end
P_RunThinkers(d);
P_UpdateSpecials(d);
P_RespawnSpecials(d);
d.leveltime = d.leveltime + 1;
end
