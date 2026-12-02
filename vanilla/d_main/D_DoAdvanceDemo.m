function D_DoAdvanceDemo(d)
%D_DOADVANCEDEMO  This cycles through the demo sequences.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
d.pl_playerstate(d.consoleplayer) = E.PST_LIVE;  % not reborn
d.advancedemo = false;
d.usergame = false;                         % no save / end game here
d.paused = false;
d.gameaction = E.ga_nothing;
commercial = strcmp(d.gamemode, 'commercial');
retail = strcmp(d.gamemode, 'retail');

if retail
    d.demosequence = mod(d.demosequence + 1, 7);
else
    d.demosequence = mod(d.demosequence + 1, 6);
end

switch d.demosequence
    case 0
        if commercial
            d.pagetic = 35 * 11;
        else
            d.pagetic = 170;
        end
        d.gamestate = E.GS_DEMOSCREEN;
        d.pagename = 'TITLEPIC';
        if commercial
            S_StartMusic(d, E.mus_dm2ttl);
        else
            S_StartMusic(d, E.mus_intro);
        end
    case 1
        G_DeferedPlayDemo(d, 'demo1');
    case 2
        d.pagetic = 200;
        d.gamestate = E.GS_DEMOSCREEN;
        d.pagename = 'CREDIT';
    case 3
        G_DeferedPlayDemo(d, 'demo2');
    case 4
        d.gamestate = E.GS_DEMOSCREEN;
        if commercial
            d.pagetic = 35 * 11;
            d.pagename = 'TITLEPIC';
            S_StartMusic(d, E.mus_dm2ttl);
        else
            d.pagetic = 200;
            if retail
                d.pagename = 'CREDIT';
            else
                d.pagename = 'HELP2';
            end
        end
    case 5
        G_DeferedPlayDemo(d, 'demo3');
    case 6
        % THE DEFINITIVE DOOM Special Edition demo
        G_DeferedPlayDemo(d, 'demo4');
end
end
