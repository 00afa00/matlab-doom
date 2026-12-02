function P_SpawnPlayer(d, spot)
%P_SPAWNPLAYER  Spawn a player at a spot [x y angle type options]. Called when a player
%   is spawned on the level. Most of the player structure stays unchanged between levels.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
type = spot(4);

% not playing? The type is the player number from 1 to 4.
if ~d.playeringame(type)
    return;
end

p = type;

if d.pl_playerstate(p) == E.PST_REBORN
    G_PlayerReborn(d, p);
end

x = spot(1) * 65536;
y = spot(2) * 65536;
z = E.ONFLOORZ;
mobj = P_SpawnMobj(d, x, y, z, E.MT_PLAYER);

% set color translations for player sprites
if type > 1
    d.mo_flags(mobj) = bitor(d.mo_flags(mobj), (type - 1) * 2 ^ E.MF_TRANSSHIFT);
end

d.mo_angle(mobj) = mod(E.ANG45 * fix(spot(3) / 45), 4294967296);
d.mo_player(mobj) = p;
d.mo_health(mobj) = d.pl_health(p);

d.pl_mo(p) = mobj;
d.pl_playerstate(p) = E.PST_LIVE;
d.pl_refire(p) = 0;
d.pl_message{p} = '';
d.pl_damagecount(p) = 0;
d.pl_bonuscount(p) = 0;
d.pl_extralight(p) = 0;
d.pl_fixedcolormap(p) = 0;
d.pl_viewheight(p) = E.VIEWHEIGHT;

% setup gun psprite
P_SetupPsprites(d, p);

% give all cards in death match mode
if d.deathmatch
    for i = 0:E.NUMCARDS - 1
        d.pl_cards(p, i + 1) = 1;
    end
end

if type == d.consoleplayer
    % wake up the status bar
    ST_Start(d);
    % wake up the heads up text
    HU_Start(d);
end
end
