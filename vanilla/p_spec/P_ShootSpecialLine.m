function P_ShootSpecialLine(d, thing, line)
%P_SHOOTSPECIALLINE  IMPACT SPECIALS. Called when a thing shoots a special line.
E = d.E;

% Impacts that other things can activate.
if d.mo_player(thing) == 0
    ok = 0;
    switch d.ln_special(line)
        case 46
            % OPEN DOOR IMPACT
            ok = 1;
    end
    if ~ok
        return;
    end
end

switch d.ln_special(line)
    case 24
        % RAISE FLOOR
        EV_DoFloor(d, line, E.raiseFloor);
        P_ChangeSwitchTexture(d, line, 0);

    case 46
        % OPEN DOOR
        EV_DoDoor(d, line, E.open);
        P_ChangeSwitchTexture(d, line, 1);

    case 47
        % RAISE FLOOR NEAR AND CHANGE
        EV_DoPlat(d, line, E.raiseToNearestAndChange, 0);
        P_ChangeSwitchTexture(d, line, 0);
end
end
