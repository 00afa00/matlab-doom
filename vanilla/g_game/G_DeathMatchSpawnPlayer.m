function G_DeathMatchSpawnPlayer(d, p)
%G_DEATHMATCHSPAWNPLAYER  Spawn at one of the random deathmatch spots.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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
