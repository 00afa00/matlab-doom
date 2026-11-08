function P_SetPsprite(d, p, position, stnum)
%P_SETPSPRITE  Put a player's weapon or flash sprite (position 1 or 2) in a state.
while true
    if ~stnum
        % object removed itself
        d.psp_state(p, position) = 0;
        break;
    end

    d.psp_state(p, position) = stnum;
    d.psp_tics(p, position) = d.st_tics(stnum + 1);    % could be 0

    if d.st_misc1(stnum + 1)
        % coordinate set
        d.psp_sx(p, position) = d.st_misc1(stnum + 1) * 65536;
        d.psp_sy(p, position) = d.st_misc2(stnum + 1) * 65536;
    end

    % Call action routine. Modified handling.
    s = d.st_action(stnum + 1);
    if s > 0
        d.actions{s}(d, p, position);
        if ~d.psp_state(p, position)
            break;
        end
    end

    stnum = d.st_nextstate(d.psp_state(p, position) + 1);

    if d.psp_tics(p, position)
        break;
    end
end
% an initial state of 0 could cycle through
end
