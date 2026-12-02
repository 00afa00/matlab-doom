function EV_VerticalDoor(d, line, thing)
%EV_VERTICALDOOR  Open a door manually, no tag value.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

side = 0; % only front sides can be used

% Check for locks
player = d.mo_player(thing);

switch d.ln_special(line)
    case {26, 32} % Blue Lock
        if player == 0
            return;
        end

        if d.pl_cards(player, E.it_bluecard + 1) == 0 && d.pl_cards(player, E.it_blueskull + 1) == 0
            d.pl_message{player} = 'You need a blue key to open this door'; % PD_BLUEK
            S_StartSound(d, 0, E.sfx_oof);
            return;
        end

    case {27, 34} % Yellow Lock
        if player == 0
            return;
        end

        if d.pl_cards(player, E.it_yellowcard + 1) == 0 && d.pl_cards(player, E.it_yellowskull + 1) == 0
            d.pl_message{player} = 'You need a yellow key to open this door'; % PD_YELLOWK
            S_StartSound(d, 0, E.sfx_oof);
            return;
        end

    case {28, 33} % Red Lock
        if player == 0
            return;
        end

        if d.pl_cards(player, E.it_redcard + 1) == 0 && d.pl_cards(player, E.it_redskull + 1) == 0
            d.pl_message{player} = 'You need a red key to open this door'; % PD_REDK
            S_StartSound(d, 0, E.sfx_oof);
            return;
        end
end

% if the sector has an active thinker, use it
sec = d.sd_sector(d.ln_sidenum(line, bitxor(side, 1) + 1));

if d.sec_specialdata(sec) ~= 0
    door = d.sec_specialdata(sec);
    switch d.ln_special(line)
        case {1, 26, 27, 28, 117} % ONLY FOR "RAISE" DOORS, NOT "OPEN"s
            % The thinker may not be a door. C treats it as one regardless.
            f = directionField(d.th_data{door});
            if d.th_data{door}.(f) == -1
                d.th_data{door}.(f) = 1; % go back up
            else
                if d.mo_player(thing) == 0
                    return; % JDC: bad guys never close doors
                end

                d.th_data{door}.(f) = -1; % start going down immediately
            end
            return;
    end
end

% for proper sound
switch d.ln_special(line)
    case {117, ... % BLAZING DOOR RAISE
          118}     % BLAZING DOOR OPEN
        S_StartSector(d, sec, E.sfx_bdopn);

    case {1, ... % NORMAL DOOR SOUND
          31}
        S_StartSector(d, sec, E.sfx_doropn);

    otherwise % LOCKED DOOR SOUND
        S_StartSector(d, sec, E.sfx_doropn);
end

% new door thinker
id = d.newThinker();
P_AddThinker(d, id, E.TH_VERTICALDOOR);
d.sec_specialdata(sec) = id;
door = struct('type', 0, 'sector', sec, 'topheight', 0, 'speed', E.VDOORSPEED, ...
    'direction', 1, 'topwait', E.VDOORWAIT, 'topcountdown', 0);

switch d.ln_special(line)
    case {1, 26, 27, 28}
        door.type = E.normal;

    case {31, 32, 33, 34}
        door.type = E.open;
        d.ln_special(line) = 0;

    case 117 % blazing door raise
        door.type = E.blazeRaise;
        door.speed = E.VDOORSPEED * 4;

    case 118 % blazing door open
        door.type = E.blazeOpen;
        d.ln_special(line) = 0;
        door.speed = E.VDOORSPEED * 4;
end

% find the top and bottom of the movement range
door.topheight = P_FindLowestCeilingSurrounding(d, sec);
door.topheight = wrap32(door.topheight - 4 * 65536);
d.th_data{id} = door;
end

function f = directionField(s)
% The field that lies where vldoor_t has direction, in the structs of 32-bit Doom: C reads
% and writes that memory whatever type of thinker the sector's specialdata really is.
if isfield(s, 'topwait')
    f = 'direction';
elseif isfield(s, 'floordestheight')
    f = 'newspecial';
elseif isfield(s, 'bottomheight')
    f = 'speed';
else
    f = 'wait';
end
end
