function G_DoReborn(d, p)
%G_DOREBORN  A player needs to come back.
if ~d.netgame
    d.gameaction = d.E.ga_loadlevel;        % reload the level from scratch
    return;
end
% Respawn at the start. First dissociate the corpse.
d.mo_player(d.pl_mo(p)) = 0;
if d.deathmatch
    G_DeathMatchSpawnPlayer(d, p);
    return;
end
if G_CheckSpot(d, p, d.playerstarts(p, :))
    P_SpawnPlayer(d, d.playerstarts(p, :));
    return;
end
% Try to spawn at one of the other players' spots.
for i = 1:4
    if G_CheckSpot(d, p, d.playerstarts(i, :))
        spot = d.playerstarts(i, :);
        spot(4) = p;                        % fake as the other player
        P_SpawnPlayer(d, spot);
        return;
    end
end
P_SpawnPlayer(d, d.playerstarts(p, :));
end
