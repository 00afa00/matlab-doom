function G_DeferedInitNew(d, skill, episode, map)
%G_DEFEREDINITNEW  Start a new game at the next tic.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.d_skill = skill;
d.d_episode = episode;
d.d_map = map;
d.gameaction = d.E.ga_newgame;
end
