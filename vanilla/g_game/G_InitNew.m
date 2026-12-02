function G_InitNew(d, skill, episode, map)
%G_INITNEW  Start a new game on a skill, episode and map.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if d.paused
    d.paused = false;
    S_ResumeSound(d);
end
if skill > E.sk_nightmare, skill = E.sk_nightmare; end
if episode < 1, episode = 1; end
switch d.gamemode
    case 'retail'
        if episode > 4, episode = 4; end
    case 'shareware'
        if episode > 1, episode = 1; end
    otherwise
        if episode > 3, episode = 3; end
end
if map < 1, map = 1; end
if map > 9 && ~strcmp(d.gamemode, 'commercial'), map = 9; end

M_ClearRandom(d);
d.respawnmonsters = skill == E.sk_nightmare || d.respawnparm;

if d.fastparm || (skill == E.sk_nightmare && d.gameskill ~= E.sk_nightmare)
    range = (E.S_SARG_RUN1 : E.S_SARG_PAIN2) + 1;
    d.st_tics(range) = floor(d.st_tics(range) / 2);
    d.mi_speed(E.MT_BRUISERSHOT + 1) = 20 * 65536;
    d.mi_speed(E.MT_HEADSHOT + 1) = 20 * 65536;
    d.mi_speed(E.MT_TROOPSHOT + 1) = 20 * 65536;
elseif skill ~= E.sk_nightmare && d.gameskill == E.sk_nightmare
    range = (E.S_SARG_RUN1 : E.S_SARG_PAIN2) + 1;
    d.st_tics(range) = d.st_tics(range) * 2;
    d.mi_speed(E.MT_BRUISERSHOT + 1) = 15 * 65536;
    d.mi_speed(E.MT_HEADSHOT + 1) = 10 * 65536;
    d.mi_speed(E.MT_TROOPSHOT + 1) = 10 * 65536;
end

% Force the players to be initialized upon the first level load.
d.pl_playerstate(:) = E.PST_REBORN;
d.usergame = true;                          % will be set false if a demo
d.paused = false;
d.demoplayback = false;
d.automapactive = false;
d.viewactive = true;
d.gameepisode = episode;
d.gamemap = map;
d.gameskill = skill;

% set the sky map for the episode
if strcmp(d.gamemode, 'commercial')
    d.skytexture = R_TextureNumForName(d, 'SKY3');
    if d.gamemap < 12
        d.skytexture = R_TextureNumForName(d, 'SKY1');
    elseif d.gamemap < 21
        d.skytexture = R_TextureNumForName(d, 'SKY2');
    end
else
    switch episode
        case 1
            d.skytexture = R_TextureNumForName(d, 'SKY1');
        case 2
            d.skytexture = R_TextureNumForName(d, 'SKY2');
        case 3
            d.skytexture = R_TextureNumForName(d, 'SKY3');
        case 4
            d.skytexture = R_TextureNumForName(d, 'SKY4');
    end
end
G_DoLoadLevel(d);
end
