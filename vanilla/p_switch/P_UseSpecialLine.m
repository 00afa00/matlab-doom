function used = P_UseSpecialLine(d, thing, line, side)
%P_USESPECIALLINE  Called when a thing uses a special line.
%   Only the front sides of lines are usable.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% Err...
% Use the back sides of VERY SPECIAL lines...
if side ~= 0
    switch d.ln_special(line)
        case 124
            % Sliding door open&close
            % UNUSED?

        otherwise
            used = false;
            return;
    end
end

% Switches that other things can activate.
if d.mo_player(thing) == 0
    % never open secret doors
    if bitand(d.ln_flags(line), E.ML_SECRET)
        used = false;
        return;
    end

    switch d.ln_special(line)
        case {1, ...  % MANUAL DOOR RAISE
              32, ... % MANUAL BLUE
              33, ... % MANUAL RED
              34}     % MANUAL YELLOW

        otherwise
            used = false;
            return;
    end
end

% do something
switch d.ln_special(line)
    % MANUALS
    case {1, ...   % Vertical Door
          26, ...  % Blue Door/Locked
          27, ...  % Yellow Door /Locked
          28, ...  % Red Door /Locked
          31, ...  % Manual door open
          32, ...  % Blue locked door open
          33, ...  % Red locked door open
          34, ...  % Yellow locked door open
          117, ... % Blazing door raise
          118}     % Blazing door open
        EV_VerticalDoor(d, line, thing);

    % UNUSED - Door Slide Open&Close
    % case 124:
    % EV_SlidingDoor (line, thing);
    % break;

    % SWITCHES
    case 7
        % Build Stairs
        if EV_BuildStairs(d, line, E.build8)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 9
        % Change Donut
        if EV_DoDonut(d, line)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 11
        % Exit level
        P_ChangeSwitchTexture(d, line, 0);
        G_ExitLevel(d);

    case 14
        % Raise Floor 32 and change texture
        if EV_DoPlat(d, line, E.raiseAndChange, 32)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 15
        % Raise Floor 24 and change texture
        if EV_DoPlat(d, line, E.raiseAndChange, 24)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 18
        % Raise Floor to next highest floor
        if EV_DoFloor(d, line, E.raiseFloorToNearest)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 20
        % Raise Plat next highest floor and change texture
        if EV_DoPlat(d, line, E.raiseToNearestAndChange, 0)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 21
        % PlatDownWaitUpStay
        if EV_DoPlat(d, line, E.downWaitUpStay, 0)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 23
        % Lower Floor to Lowest
        if EV_DoFloor(d, line, E.lowerFloorToLowest)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 29
        % Raise Door
        if EV_DoDoor(d, line, E.normal)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 41
        % Lower Ceiling to Floor
        if EV_DoCeiling(d, line, E.lowerToFloor)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 71
        % Turbo Lower Floor
        if EV_DoFloor(d, line, E.turboLower)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 49
        % Ceiling Crush And Raise
        if EV_DoCeiling(d, line, E.crushAndRaise)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 50
        % Close Door
        if EV_DoDoor(d, line, E.close)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 51
        % Secret EXIT
        P_ChangeSwitchTexture(d, line, 0);
        G_SecretExitLevel(d);

    case 55
        % Raise Floor Crush
        if EV_DoFloor(d, line, E.raiseFloorCrush)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 101
        % Raise Floor
        if EV_DoFloor(d, line, E.raiseFloor)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 102
        % Lower Floor to Surrounding floor height
        if EV_DoFloor(d, line, E.lowerFloor)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 103
        % Open Door
        if EV_DoDoor(d, line, E.open)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 111
        % Blazing Door Raise (faster than TURBO!)
        if EV_DoDoor(d, line, E.blazeRaise)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 112
        % Blazing Door Open (faster than TURBO!)
        if EV_DoDoor(d, line, E.blazeOpen)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 113
        % Blazing Door Close (faster than TURBO!)
        if EV_DoDoor(d, line, E.blazeClose)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 122
        % Blazing PlatDownWaitUpStay
        if EV_DoPlat(d, line, E.blazeDWUS, 0)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 127
        % Build Stairs Turbo 16
        if EV_BuildStairs(d, line, E.turbo16)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 131
        % Raise Floor Turbo
        if EV_DoFloor(d, line, E.raiseFloorTurbo)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case {133, ... % BlzOpenDoor BLUE
          135, ... % BlzOpenDoor RED
          137}     % BlzOpenDoor YELLOW
        if EV_DoLockedDoor(d, line, E.blazeOpen, thing)
            P_ChangeSwitchTexture(d, line, 0);
        end

    case 140
        % Raise Floor 512
        if EV_DoFloor(d, line, E.raiseFloor512)
            P_ChangeSwitchTexture(d, line, 0);
        end

    % BUTTONS
    case 42
        % Close Door
        if EV_DoDoor(d, line, E.close)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 43
        % Lower Ceiling to Floor
        if EV_DoCeiling(d, line, E.lowerToFloor)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 45
        % Lower Floor to Surrounding floor height
        if EV_DoFloor(d, line, E.lowerFloor)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 60
        % Lower Floor to Lowest
        if EV_DoFloor(d, line, E.lowerFloorToLowest)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 61
        % Open Door
        if EV_DoDoor(d, line, E.open)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 62
        % PlatDownWaitUpStay
        if EV_DoPlat(d, line, E.downWaitUpStay, 1)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 63
        % Raise Door
        if EV_DoDoor(d, line, E.normal)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 64
        % Raise Floor to ceiling
        if EV_DoFloor(d, line, E.raiseFloor)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 66
        % Raise Floor 24 and change texture
        if EV_DoPlat(d, line, E.raiseAndChange, 24)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 67
        % Raise Floor 32 and change texture
        if EV_DoPlat(d, line, E.raiseAndChange, 32)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 65
        % Raise Floor Crush
        if EV_DoFloor(d, line, E.raiseFloorCrush)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 68
        % Raise Plat to next highest floor and change texture
        if EV_DoPlat(d, line, E.raiseToNearestAndChange, 0)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 69
        % Raise Floor to next highest floor
        if EV_DoFloor(d, line, E.raiseFloorToNearest)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 70
        % Turbo Lower Floor
        if EV_DoFloor(d, line, E.turboLower)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 114
        % Blazing Door Raise (faster than TURBO!)
        if EV_DoDoor(d, line, E.blazeRaise)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 115
        % Blazing Door Open (faster than TURBO!)
        if EV_DoDoor(d, line, E.blazeOpen)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 116
        % Blazing Door Close (faster than TURBO!)
        if EV_DoDoor(d, line, E.blazeClose)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 123
        % Blazing PlatDownWaitUpStay
        if EV_DoPlat(d, line, E.blazeDWUS, 0)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 132
        % Raise Floor Turbo
        if EV_DoFloor(d, line, E.raiseFloorTurbo)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case {99, ...  % BlzOpenDoor BLUE
          134, ... % BlzOpenDoor RED
          136}     % BlzOpenDoor YELLOW
        if EV_DoLockedDoor(d, line, E.blazeOpen, thing)
            P_ChangeSwitchTexture(d, line, 1);
        end

    case 138
        % Light Turn On
        EV_LightTurnOn(d, line, 255);
        P_ChangeSwitchTexture(d, line, 1);

    case 139
        % Light Turn Off
        EV_LightTurnOn(d, line, 35);
        P_ChangeSwitchTexture(d, line, 1);
end

used = true;
end
