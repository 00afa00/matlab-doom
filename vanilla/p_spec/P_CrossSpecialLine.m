function P_CrossSpecialLine(d, linenum, side, thing)
%P_CROSSSPECIALLINE  TRIGGER. Called every time a thing origin is about to cross a line
%   with a non 0 special. LINENUM is a line id.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
line = linenum;

% Triggers that other things can activate
if d.mo_player(thing) == 0
    % Things that should NOT trigger specials...
    switch d.mo_type(thing)
        case {E.MT_ROCKET, E.MT_PLASMA, E.MT_BFG, E.MT_TROOPSHOT, E.MT_HEADSHOT, E.MT_BRUISERSHOT}
            return;
    end

    ok = 0;
    switch d.ln_special(line)
        case {39, ...  % TELEPORT TRIGGER
              97, ...  % TELEPORT RETRIGGER
              125, ... % TELEPORT MONSTERONLY TRIGGER
              126, ... % TELEPORT MONSTERONLY RETRIGGER
              4, ...   % RAISE DOOR
              10, ...  % PLAT DOWN-WAIT-UP-STAY TRIGGER
              88}      % PLAT DOWN-WAIT-UP-STAY RETRIGGER
            ok = 1;
    end
    if ~ok
        return;
    end
end

switch d.ln_special(line)
    % TRIGGERS.
    % All from here to RETRIGGERS.
    case 2
        % Open Door
        EV_DoDoor(d, line, E.open);
        d.ln_special(line) = 0;

    case 3
        % Close Door
        EV_DoDoor(d, line, E.close);
        d.ln_special(line) = 0;

    case 4
        % Raise Door
        EV_DoDoor(d, line, E.normal);
        d.ln_special(line) = 0;

    case 5
        % Raise Floor
        EV_DoFloor(d, line, E.raiseFloor);
        d.ln_special(line) = 0;

    case 6
        % Fast Ceiling Crush & Raise
        EV_DoCeiling(d, line, E.fastCrushAndRaise);
        d.ln_special(line) = 0;

    case 8
        % Build Stairs
        EV_BuildStairs(d, line, E.build8);
        d.ln_special(line) = 0;

    case 10
        % PlatDownWaitUp
        EV_DoPlat(d, line, E.downWaitUpStay, 0);
        d.ln_special(line) = 0;

    case 12
        % Light Turn On - brightest near
        EV_LightTurnOn(d, line, 0);
        d.ln_special(line) = 0;

    case 13
        % Light Turn On 255
        EV_LightTurnOn(d, line, 255);
        d.ln_special(line) = 0;

    case 16
        % Close Door 30
        EV_DoDoor(d, line, E.close30ThenOpen);
        d.ln_special(line) = 0;

    case 17
        % Start Light Strobing
        EV_StartLightStrobing(d, line);
        d.ln_special(line) = 0;

    case 19
        % Lower Floor
        EV_DoFloor(d, line, E.lowerFloor);
        d.ln_special(line) = 0;

    case 22
        % Raise floor to nearest height and change texture
        EV_DoPlat(d, line, E.raiseToNearestAndChange, 0);
        d.ln_special(line) = 0;

    case 25
        % Ceiling Crush and Raise
        EV_DoCeiling(d, line, E.crushAndRaise);
        d.ln_special(line) = 0;

    case 30
        % Raise floor to shortest texture height
        %  on either side of lines.
        EV_DoFloor(d, line, E.raiseToTexture);
        d.ln_special(line) = 0;

    case 35
        % Lights Very Dark
        EV_LightTurnOn(d, line, 35);
        d.ln_special(line) = 0;

    case 36
        % Lower Floor (TURBO)
        EV_DoFloor(d, line, E.turboLower);
        d.ln_special(line) = 0;

    case 37
        % LowerAndChange
        EV_DoFloor(d, line, E.lowerAndChange);
        d.ln_special(line) = 0;

    case 38
        % Lower Floor To Lowest
        EV_DoFloor(d, line, E.lowerFloorToLowest);
        d.ln_special(line) = 0;

    case 39
        % TELEPORT!
        EV_Teleport(d, line, side, thing);
        d.ln_special(line) = 0;

    case 40
        % RaiseCeilingLowerFloor
        EV_DoCeiling(d, line, E.raiseToHighest);
        EV_DoFloor(d, line, E.lowerFloorToLowest);
        d.ln_special(line) = 0;

    case 44
        % Ceiling Crush
        EV_DoCeiling(d, line, E.lowerAndCrush);
        d.ln_special(line) = 0;

    case 52
        % EXIT!
        G_ExitLevel(d);

    case 53
        % Perpetual Platform Raise
        EV_DoPlat(d, line, E.perpetualRaise, 0);
        d.ln_special(line) = 0;

    case 54
        % Platform Stop
        EV_StopPlat(d, line);
        d.ln_special(line) = 0;

    case 56
        % Raise Floor Crush
        EV_DoFloor(d, line, E.raiseFloorCrush);
        d.ln_special(line) = 0;

    case 57
        % Ceiling Crush Stop
        EV_CeilingCrushStop(d, line);
        d.ln_special(line) = 0;

    case 58
        % Raise Floor 24
        EV_DoFloor(d, line, E.raiseFloor24);
        d.ln_special(line) = 0;

    case 59
        % Raise Floor 24 And Change
        EV_DoFloor(d, line, E.raiseFloor24AndChange);
        d.ln_special(line) = 0;

    case 104
        % Turn lights off in sector(tag)
        EV_TurnTagLightsOff(d, line);
        d.ln_special(line) = 0;

    case 108
        % Blazing Door Raise (faster than TURBO!)
        EV_DoDoor(d, line, E.blazeRaise);
        d.ln_special(line) = 0;

    case 109
        % Blazing Door Open (faster than TURBO!)
        EV_DoDoor(d, line, E.blazeOpen);
        d.ln_special(line) = 0;

    case 100
        % Build Stairs Turbo 16
        EV_BuildStairs(d, line, E.turbo16);
        d.ln_special(line) = 0;

    case 110
        % Blazing Door Close (faster than TURBO!)
        EV_DoDoor(d, line, E.blazeClose);
        d.ln_special(line) = 0;

    case 119
        % Raise floor to nearest surr. floor
        EV_DoFloor(d, line, E.raiseFloorToNearest);
        d.ln_special(line) = 0;

    case 121
        % Blazing PlatDownWaitUpStay
        EV_DoPlat(d, line, E.blazeDWUS, 0);
        d.ln_special(line) = 0;

    case 124
        % Secret EXIT
        G_SecretExitLevel(d);

    case 125
        % TELEPORT MonsterONLY
        if d.mo_player(thing) == 0
            EV_Teleport(d, line, side, thing);
            d.ln_special(line) = 0;
        end

    case 130
        % Raise Floor Turbo
        EV_DoFloor(d, line, E.raiseFloorTurbo);
        d.ln_special(line) = 0;

    case 141
        % Silent Ceiling Crush & Raise
        EV_DoCeiling(d, line, E.silentCrushAndRaise);
        d.ln_special(line) = 0;

    % RETRIGGERS.  All from here till end.
    case 72
        % Ceiling Crush
        EV_DoCeiling(d, line, E.lowerAndCrush);

    case 73
        % Ceiling Crush and Raise
        EV_DoCeiling(d, line, E.crushAndRaise);

    case 74
        % Ceiling Crush Stop
        EV_CeilingCrushStop(d, line);

    case 75
        % Close Door
        EV_DoDoor(d, line, E.close);

    case 76
        % Close Door 30
        EV_DoDoor(d, line, E.close30ThenOpen);

    case 77
        % Fast Ceiling Crush & Raise
        EV_DoCeiling(d, line, E.fastCrushAndRaise);

    case 79
        % Lights Very Dark
        EV_LightTurnOn(d, line, 35);

    case 80
        % Light Turn On - brightest near
        EV_LightTurnOn(d, line, 0);

    case 81
        % Light Turn On 255
        EV_LightTurnOn(d, line, 255);

    case 82
        % Lower Floor To Lowest
        EV_DoFloor(d, line, E.lowerFloorToLowest);

    case 83
        % Lower Floor
        EV_DoFloor(d, line, E.lowerFloor);

    case 84
        % LowerAndChange
        EV_DoFloor(d, line, E.lowerAndChange);

    case 86
        % Open Door
        EV_DoDoor(d, line, E.open);

    case 87
        % Perpetual Platform Raise
        EV_DoPlat(d, line, E.perpetualRaise, 0);

    case 88
        % PlatDownWaitUp
        EV_DoPlat(d, line, E.downWaitUpStay, 0);

    case 89
        % Platform Stop
        EV_StopPlat(d, line);

    case 90
        % Raise Door
        EV_DoDoor(d, line, E.normal);

    case 91
        % Raise Floor
        EV_DoFloor(d, line, E.raiseFloor);

    case 92
        % Raise Floor 24
        EV_DoFloor(d, line, E.raiseFloor24);

    case 93
        % Raise Floor 24 And Change
        EV_DoFloor(d, line, E.raiseFloor24AndChange);

    case 94
        % Raise Floor Crush
        EV_DoFloor(d, line, E.raiseFloorCrush);

    case 95
        % Raise floor to nearest height
        % and change texture.
        EV_DoPlat(d, line, E.raiseToNearestAndChange, 0);

    case 96
        % Raise floor to shortest texture height
        % on either side of lines.
        EV_DoFloor(d, line, E.raiseToTexture);

    case 97
        % TELEPORT!
        EV_Teleport(d, line, side, thing);

    case 98
        % Lower Floor (TURBO)
        EV_DoFloor(d, line, E.turboLower);

    case 105
        % Blazing Door Raise (faster than TURBO!)
        EV_DoDoor(d, line, E.blazeRaise);

    case 106
        % Blazing Door Open (faster than TURBO!)
        EV_DoDoor(d, line, E.blazeOpen);

    case 107
        % Blazing Door Close (faster than TURBO!)
        EV_DoDoor(d, line, E.blazeClose);

    case 120
        % Blazing PlatDownWaitUpStay.
        EV_DoPlat(d, line, E.blazeDWUS, 0);

    case 126
        % TELEPORT MonsterONLY.
        if d.mo_player(thing) == 0
            EV_Teleport(d, line, side, thing);
        end

    case 128
        % Raise To Nearest Floor
        EV_DoFloor(d, line, E.raiseFloorToNearest);

    case 129
        % Raise Floor Turbo
        EV_DoFloor(d, line, E.raiseFloorTurbo);
end
end
