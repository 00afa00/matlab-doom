function eat = ST_Responder(d, ev)
%ST_RESPONDER  Respond to keyboard input events, intercept cheats. It always returns false.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

ev_keydown = 0;
ev_keyup = 1;
AM_MSGHEADER = 97 * 16777216 + 109 * 65536;     % ('a'<<24)+('m'<<16)
AM_MSGENTERED = AM_MSGHEADER + 101 * 256;       % 'e'<<8
AM_MSGEXITED = AM_MSGHEADER + 120 * 256;        % 'x'<<8
E = d.E;
S = dstrings();
eat = false;
key = ev.data1;
p = d.st_plyr;

% Filter automap on/off.
if ev.type == ev_keyup && floor(mod(key, 4294967296) / 65536) * 65536 == AM_MSGHEADER
    switch key
        case AM_MSGENTERED
            d.st_gamestate = 0;             % AutomapState
            d.st_firsttime = true;
        case AM_MSGEXITED
            d.st_gamestate = 1;             % FirstPersonState
    end

% if a user keypress...
elseif ev.type == ev_keydown
    if ~d.netgame
        % b. - enabled for more debug fun.

        % 'dqd' cheat for toggleable god mode
        [d.cheat_god, rc] = cht_CheckCheat(d, d.cheat_god, key);
        if rc
            d.pl_cheats(p) = bitxor(d.pl_cheats(p), E.CF_GODMODE);
            if bitand(d.pl_cheats(p), E.CF_GODMODE)
                if d.pl_mo(p) > 0
                    d.mo_health(d.pl_mo(p)) = 100;
                end
                d.pl_health(p) = 100;
                d.pl_message{p} = S.STSTR_DQDON;
            else
                d.pl_message{p} = S.STSTR_DQDOFF;
            end
        else
            % 'fa' cheat for killer fucking arsenal
            [d.cheat_ammonokey, rc] = cht_CheckCheat(d, d.cheat_ammonokey, key);
            if rc
                d.pl_armorpoints(p) = 200;
                d.pl_armortype(p) = 2;
                d.pl_weaponowned(p, 1:E.NUMWEAPONS) = 1;
                d.pl_ammo(p, 1:E.NUMAMMO) = d.pl_maxammo(p, 1:E.NUMAMMO);
                d.pl_message{p} = S.STSTR_FAADDED;
            else
                % 'kfa' cheat for key full ammo
                [d.cheat_ammo, rc] = cht_CheckCheat(d, d.cheat_ammo, key);
                if rc
                    d.pl_armorpoints(p) = 200;
                    d.pl_armortype(p) = 2;
                    d.pl_weaponowned(p, 1:E.NUMWEAPONS) = 1;
                    d.pl_ammo(p, 1:E.NUMAMMO) = d.pl_maxammo(p, 1:E.NUMAMMO);
                    d.pl_cards(p, 1:E.NUMCARDS) = 1;
                    d.pl_message{p} = S.STSTR_KFAADDED;
                else
                    % 'mus' cheat for changing music
                    [d.cheat_mus, rc] = cht_CheckCheat(d, d.cheat_mus, key);
                    if rc
                        musCheat(d, p, S);
                    else
                        % Simplified, accepting both "noclip" and "idspispopd".
                        % no clipping mode cheat
                        [d.cheat_noclip, rc] = cht_CheckCheat(d, d.cheat_noclip, key);
                        if ~rc
                            [d.cheat_commercial_noclip, rc] = cht_CheckCheat(d, d.cheat_commercial_noclip, key);
                        end
                        if rc
                            d.pl_cheats(p) = bitxor(d.pl_cheats(p), E.CF_NOCLIP);
                            if bitand(d.pl_cheats(p), E.CF_NOCLIP)
                                d.pl_message{p} = S.STSTR_NCON;
                            else
                                d.pl_message{p} = S.STSTR_NCOFF;
                            end
                        end
                    end
                end
            end
        end

        % 'behold?' power-up cheats
        for i = 0:5
            [d.cheat_powerup(i + 1), rc] = cht_CheckCheat(d, d.cheat_powerup(i + 1), key);
            if rc
                if d.pl_powers(p, i + 1) == 0
                    P_GivePower(d, p, i);
                elseif i ~= E.pw_strength
                    d.pl_powers(p, i + 1) = 1;
                else
                    d.pl_powers(p, i + 1) = 0;
                end
                d.pl_message{p} = S.STSTR_BEHOLDX;
            end
        end

        % 'behold' power-up menu
        [d.cheat_powerup(7), rc] = cht_CheckCheat(d, d.cheat_powerup(7), key);
        if rc
            d.pl_message{p} = S.STSTR_BEHOLD;
        else
            % 'choppers' invulnerability & chainsaw
            [d.cheat_choppers, rc] = cht_CheckCheat(d, d.cheat_choppers, key);
            if rc
                d.pl_weaponowned(p, E.wp_chainsaw + 1) = 1;
                d.pl_powers(p, E.pw_invulnerability + 1) = 1;
                d.pl_message{p} = S.STSTR_CHOPPERS;
            else
                % 'mypos' for player position
                [d.cheat_mypos, rc] = cht_CheckCheat(d, d.cheat_mypos, key);
                if rc
                    mo = d.pl_mo(d.consoleplayer);
                    d.pl_message{p} = sprintf('ang=0x%x;x,y=(0x%x,0x%x)', d.mo_angle(mo), ...
                        mod(d.mo_x(mo), 4294967296), mod(d.mo_y(mo), 4294967296));
                end
            end
        end
    end

    % 'clev' change-level cheat
    [d.cheat_clev, rc] = cht_CheckCheat(d, d.cheat_clev, key);
    if rc
        [d.cheat_clev, buf] = cht_GetParam(d, d.cheat_clev);

        if strcmp(d.gamemode, 'commercial')
            epsd = 0;
            map = (buf(1) - 48) * 10 + buf(2) - 48;
        else
            epsd = buf(1) - 48;
            map = buf(2) - 48;
        end

        % Catch invalid maps.
        if epsd < 1
            return;
        end
        if map < 1
            return;
        end

        % Ohmygod - this is not going to work.
        if strcmp(d.gamemode, 'retail') && (epsd > 4 || map > 9)
            return;
        end
        if strcmp(d.gamemode, 'registered') && (epsd > 3 || map > 9)
            return;
        end
        if strcmp(d.gamemode, 'shareware') && (epsd > 1 || map > 9)
            return;
        end
        if strcmp(d.gamemode, 'commercial') && (epsd > 1 || map > 34)
            return;
        end

        % So be it.
        d.pl_message{p} = S.STSTR_CLEV;
        G_DeferedInitNew(d, d.gameskill, epsd, map);
    end
end
end

function musCheat(d, p, S)
mus_e1m1 = 1;
mus_runnin = 33;
d.pl_message{p} = S.STSTR_MUS;
[d.cheat_mus, buf] = cht_GetParam(d, d.cheat_mus);

if strcmp(d.gamemode, 'commercial')
    musnum = mus_runnin + (buf(1) - 48) * 10 + buf(2) - 48 - 1;

    if (buf(1) - 48) * 10 + buf(2) - 48 > 35
        d.pl_message{p} = S.STSTR_NOMUS;
    else
        S_ChangeMusic(d, musnum, 1);
    end
else
    musnum = mus_e1m1 + (buf(1) - 49) * 9 + (buf(2) - 49);

    if (buf(1) - 49) * 9 + buf(2) - 49 > 31
        d.pl_message{p} = S.STSTR_NOMUS;
    else
        S_ChangeMusic(d, musnum, 1);
    end
end
end
