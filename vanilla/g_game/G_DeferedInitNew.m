function G_DeferedInitNew(d, skill, episode, map)
%G_DEFEREDINITNEW  Start a new game at the next tic.
d.d_skill = skill;
d.d_episode = episode;
d.d_map = map;
d.gameaction = d.E.ga_newgame;
end
