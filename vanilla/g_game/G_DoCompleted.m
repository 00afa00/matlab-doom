function G_DoCompleted(d)
%G_DOCOMPLETED  The level is over: fill in wminfo and start the intermission.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
d.gameaction = E.ga_nothing;

for i = 1:4
    if d.playeringame(i)
        G_PlayerFinishLevel(d, i);          % take away cards and stuff
    end
end

if d.automapactive
    AM_Stop(d);
end

commercial = strcmp(d.gamemode, 'commercial');
if ~commercial
    switch d.gamemap
        case 8
            d.gameaction = E.ga_victory;
            return;
        case 9
            d.pl_didsecret(:) = 1;
    end
end

w = d.wminfo;
w.didsecret = d.pl_didsecret(d.consoleplayer) ~= 0;
w.epsd = d.gameepisode - 1;
w.last = d.gamemap - 1;

% wminfo.next is 0 biased, unlike gamemap
if commercial
    if d.secretexit
        switch d.gamemap
            case 15
                w.next = 30;
            case 31
                w.next = 31;
        end
    else
        switch d.gamemap
            case {31, 32}
                w.next = 15;
            otherwise
                w.next = d.gamemap;
        end
    end
else
    if d.secretexit
        w.next = 8;                         % go to secret level
    elseif d.gamemap == 9
        % returning from secret level
        switch d.gameepisode
            case 1
                w.next = 3;
            case 2
                w.next = 5;
            case 3
                w.next = 6;
            case 4
                w.next = 2;
        end
    else
        w.next = d.gamemap;                 % go to next level
    end
end

w.maxkills = d.totalkills;
w.maxitems = d.totalitems;
w.maxsecret = d.totalsecret;
w.maxfrags = 0;
if commercial
    cpars = [30 90 120 120 90 150 120 120 270 90 210 150 150 150 210 150 420 150 210 150 ...
        240 150 180 150 150 300 330 420 300 180 120 30];
    w.partime = 35 * cpars(d.gamemap);
else
    % Episode 4 reads past the array in C. In the reference's memory there come two pointers,
    % as numbers, joybuttons and mousebuttons, then angleturn, sidemove, forwardmove and a 1.
    pars = [0 0 0 0 0 0 0 0 0 0
        0 30 75 120 90 165 180 180 30 165
        0 90 90 90 120 90 360 240 30 170
        0 90 45 90 150 90 90 165 30 135
        4561740 4563116 d.angleturn d.sidemove d.forwardmove 1];
    w.partime = 35 * pars(d.gameepisode + 1, d.gamemap + 1);
end
w.pnum = d.consoleplayer - 1;

for i = 1:4
    w.plyr(i).in = d.playeringame(i);
    w.plyr(i).skills = d.pl_killcount(i);
    w.plyr(i).sitems = d.pl_itemcount(i);
    w.plyr(i).ssecret = d.pl_secretcount(i);
    w.plyr(i).stime = d.leveltime;
    w.plyr(i).frags = d.pl_frags(i, :);
end
d.wminfo = w;

d.gamestate = E.GS_INTERMISSION;
d.viewactive = false;
d.automapactive = false;

WI_Start(d);
end
