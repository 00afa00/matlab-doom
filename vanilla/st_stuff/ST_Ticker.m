function ST_Ticker(d)
%ST_TICKER  The status bar's tic.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.st_clock = d.st_clock + 1;
d.st_randomnumber = M_Random(d);
ST_updateWidgets(d);
d.st_oldhealth = d.pl_health(d.st_plyr);
end

function offset = ST_calcPainOffset(d)
health = d.pl_health(d.st_plyr);
if health > 100, health = 100; end

if health ~= d.st_calc_oldhealth
    % ST_FACESTRIDE * (((100 - health) * ST_NUMPAINFACES) / 101)
    d.st_calc_lastcalc = 8 * fix((100 - health) * 5 / 101);
    d.st_calc_oldhealth = health;
end
offset = d.st_calc_lastcalc;
end

function ST_updateFaceWidget(d)
% This is a not-very-pretty routine which handles the face states and their timing.
% The precedence of expressions is: dead > evil grin > turned head > straight ahead.
ST_TURNOFFSET = 3;
ST_OUCHOFFSET = 5;
ST_EVILGRINOFFSET = 6;
ST_RAMPAGEOFFSET = 7;
ST_GODFACE = 40;
ST_DEADFACE = 41;
ST_EVILGRINCOUNT = 70;
ST_STRAIGHTFACECOUNT = 17;
ST_TURNCOUNT = 35;
ST_RAMPAGEDELAY = 70;
ST_MUCHPAIN = 20;
E = d.E;
p = d.st_plyr;

if d.st_priority < 10
    % dead
    if d.pl_health(p) == 0
        d.st_priority = 9;
        d.st_faceindex = ST_DEADFACE;
        d.st_facecount = 1;
    end
end

if d.st_priority < 9
    if d.pl_bonuscount(p) ~= 0
        % picking up bonus
        doevilgrin = false;
        for i = 1:E.NUMWEAPONS
            if d.oldweaponsowned(i) ~= d.pl_weaponowned(p, i)
                doevilgrin = true;
                d.oldweaponsowned(i) = d.pl_weaponowned(p, i);
            end
        end
        if doevilgrin
            % evil grin if just picked up weapon
            d.st_priority = 8;
            d.st_facecount = ST_EVILGRINCOUNT;
            d.st_faceindex = ST_calcPainOffset(d) + ST_EVILGRINOFFSET;
        end
    end
end

if d.st_priority < 8
    if d.pl_damagecount(p) ~= 0 && d.pl_attacker(p) ~= 0 && d.pl_attacker(p) ~= d.pl_mo(p)
        % being attacked
        d.st_priority = 7;

        if d.pl_health(p) - d.st_oldhealth > ST_MUCHPAIN
            d.st_facecount = ST_TURNCOUNT;
            d.st_faceindex = ST_calcPainOffset(d) + ST_OUCHOFFSET;
        else
            mo = d.pl_mo(p);
            at = d.pl_attacker(p);
            badguyangle = R_PointToAngle2(d, d.mo_x(mo), d.mo_y(mo), d.mo_x(at), d.mo_y(at));

            if badguyangle > d.mo_angle(mo)
                % whether right or left
                diffang = mod(badguyangle - d.mo_angle(mo), 4294967296);
                i = diffang > E.ANG180;
            else
                % whether left or right
                diffang = mod(d.mo_angle(mo) - badguyangle, 4294967296);
                i = diffang <= E.ANG180;
            end % confusing, aint it?

            d.st_facecount = ST_TURNCOUNT;
            d.st_faceindex = ST_calcPainOffset(d);

            if diffang < E.ANG45
                % head-on
                d.st_faceindex = d.st_faceindex + ST_RAMPAGEOFFSET;
            elseif i
                % turn face right
                d.st_faceindex = d.st_faceindex + ST_TURNOFFSET;
            else
                % turn face left
                d.st_faceindex = d.st_faceindex + ST_TURNOFFSET + 1;
            end
        end
    end
end

if d.st_priority < 7
    % getting hurt because of your own damn stupidity
    if d.pl_damagecount(p) ~= 0
        if d.pl_health(p) - d.st_oldhealth > ST_MUCHPAIN
            d.st_priority = 7;
            d.st_facecount = ST_TURNCOUNT;
            d.st_faceindex = ST_calcPainOffset(d) + ST_OUCHOFFSET;
        else
            d.st_priority = 6;
            d.st_facecount = ST_TURNCOUNT;
            d.st_faceindex = ST_calcPainOffset(d) + ST_RAMPAGEOFFSET;
        end
    end
end

if d.st_priority < 6
    % rapid firing
    if d.pl_attackdown(p) ~= 0
        if d.st_lastattackdown == -1
            d.st_lastattackdown = ST_RAMPAGEDELAY;
        else
            d.st_lastattackdown = d.st_lastattackdown - 1;
            if d.st_lastattackdown == 0
                d.st_priority = 5;
                d.st_faceindex = ST_calcPainOffset(d) + ST_RAMPAGEOFFSET;
                d.st_facecount = 1;
                d.st_lastattackdown = 1;
            end
        end
    else
        d.st_lastattackdown = -1;
    end
end

if d.st_priority < 5
    % invulnerability
    if bitand(d.pl_cheats(p), E.CF_GODMODE) ~= 0 || d.pl_powers(p, E.pw_invulnerability + 1) ~= 0
        d.st_priority = 4;
        d.st_faceindex = ST_GODFACE;
        d.st_facecount = 1;
    end
end

% look left or look right if the facecount has timed out
if d.st_facecount == 0
    d.st_faceindex = ST_calcPainOffset(d) + rem(d.st_randomnumber, 3);
    d.st_facecount = ST_STRAIGHTFACECOUNT;
    d.st_priority = 0;
end

d.st_facecount = d.st_facecount - 1;
end

function ST_updateWidgets(d)
p = d.st_plyr;

% must redirect the pointer if the ready weapon has changed.
a = d.wi_ammo(d.pl_readyweapon(p) + 1);
if a == d.E.am_noammo
    d.w_ready.num = @(~) 1994;      % means "n/a"
else
    d.w_ready.num = @(d) d.pl_ammo(p, a + 1);
end
d.w_ready.data = d.pl_readyweapon(p);

% update keycard multiple widgets
for i = 1:3
    if d.pl_cards(p, i) ~= 0
        d.keyboxes(i) = i - 1;
    else
        d.keyboxes(i) = -1;
    end

    if d.pl_cards(p, i + 3) ~= 0
        d.keyboxes(i) = i - 1 + 3;
    end
end

% refresh everything if this is him coming back to life
ST_updateFaceWidget(d);

% used by the w_armsbg widget
d.st_notdeathmatch = ~d.deathmatch;

% used by w_arms[] widgets
d.st_armson = d.st_statusbaron && ~d.deathmatch;

% used by w_frags widget
d.st_fragson = d.deathmatch && d.st_statusbaron;
d.st_fragscount = 0;

for i = 1:4
    if i ~= d.consoleplayer
        d.st_fragscount = d.st_fragscount + d.pl_frags(p, i);
    else
        d.st_fragscount = d.st_fragscount - d.pl_frags(p, i);
    end
end

% get rid of chat window if up because of message
d.st_msgcounter = d.st_msgcounter - 1;
if d.st_msgcounter == 0
    d.st_chat = d.st_oldchat;
end
end
