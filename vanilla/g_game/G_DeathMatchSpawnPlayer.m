function G_DeathMatchSpawnPlayer(d, p)
%G_DEATHMATCHSPAWNPLAYER  Spawn at one of the random deathmatch spots.
selections = d.deathmatch_p;
assert(selections >= 4, 'G_DeathMatchSpawnPlayer:spots', 'Only %d deathmatch spots, 4 required', selections);
for j = 1:20
    i = mod(P_Random(d), selections) + 1;
    if G_CheckSpot(d, p, d.deathmatchstarts(i, :))
        d.deathmatchstarts(i, 4) = p;
        P_SpawnPlayer(d, d.deathmatchstarts(i, :));
        return;
    end
end
P_SpawnPlayer(d, d.playerstarts(p, :));
end
