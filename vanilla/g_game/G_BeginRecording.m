function G_BeginRecording(d)
%G_BEGINRECORDING  Write the demo's header.
d.demodata(1:13) = uint8([d.E.VERSION, d.gameskill, d.gameepisode, d.gamemap, d.deathmatch, ...
    d.respawnparm, d.fastparm, d.nomonsters, d.consoleplayer - 1, double(d.playeringame(:)')]);
d.demo_p = 13;
end
