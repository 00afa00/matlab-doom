function P_SpawnGlowingLight(d, sector)
%P_SPAWNGLOWINGLIGHT  Start a glowing light in a sector.
id = d.newThinker();

P_AddThinker(d, id, d.E.TH_GLOW);

minlight = P_FindMinSurroundingLight(d, sector, d.sec_lightlevel(sector));
maxlight = d.sec_lightlevel(sector);
d.th_data{id} = struct('sector', sector, 'minlight', minlight, 'maxlight', maxlight, 'direction', -1);

d.sec_special(sector) = 0;
end
