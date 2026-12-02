function A_BossDeath(d, mo)
%A_BOSSDEATH  Possibly trigger special effects if on first boss level.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
commercial = strcmp(d.gamemode, 'commercial');

if commercial
    if d.gamemap ~= 7
        return;
    end

    if d.mo_type(mo) ~= E.MT_FATSO && d.mo_type(mo) ~= E.MT_BABY
        return;
    end
else
    switch d.gameepisode
        case 1
            if d.gamemap ~= 8
                return;
            end

            if d.mo_type(mo) ~= E.MT_BRUISER
                return;
            end

        case 2
            if d.gamemap ~= 8
                return;
            end

            if d.mo_type(mo) ~= E.MT_CYBORG
                return;
            end

        case 3
            if d.gamemap ~= 8
                return;
            end

            if d.mo_type(mo) ~= E.MT_SPIDER
                return;
            end

        case 4
            switch d.gamemap
                case 6
                    if d.mo_type(mo) ~= E.MT_CYBORG
                        return;
                    end

                case 8
                    if d.mo_type(mo) ~= E.MT_SPIDER
                        return;
                    end

                otherwise
                    return;
            end

        otherwise
            if d.gamemap ~= 8
                return;
            end
    end
end

% make sure there is a player alive for victory
i = 1;
while i <= E.MAXPLAYERS
    if d.playeringame(i) && d.pl_health(i) > 0
        break;
    end
    i = i + 1;
end

if i == E.MAXPLAYERS + 1
    return;     % no one left alive, so do not end game
end

% scan the remaining thinkers to see if all bosses are dead
th = d.th_next(1);
while th ~= 1
    if d.th_func(th) == E.TH_MOBJ
        mo2 = th;
        if mo2 ~= mo && d.mo_type(mo2) == d.mo_type(mo) && d.mo_health(mo2) > 0
            % other boss not dead
            return;
        end
    end
    th = d.th_next(th);
end

% victory! The negative of the tag stands in for C's local line_t.
% C numbers: lowerFloorToLowest 1, raiseToTexture 5, blazeOpen 6.
if commercial
    if d.gamemap == 7
        if d.mo_type(mo) == E.MT_FATSO
            EV_DoFloor(d, -666, 1);
            return;
        end

        if d.mo_type(mo) == E.MT_BABY
            EV_DoFloor(d, -667, 5);
            return;
        end
    end
else
    switch d.gameepisode
        case 1
            EV_DoFloor(d, -666, 1);
            return;

        case 4
            switch d.gamemap
                case 6
                    EV_DoDoor(d, -666, 6);
                    return;

                case 8
                    EV_DoFloor(d, -666, 1);
                    return;
            end
    end
end

G_ExitLevel(d);
end
