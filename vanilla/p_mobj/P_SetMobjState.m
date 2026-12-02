function ok = P_SetMobjState(d, mobj, state)
%P_SETMOBJSTATE  Set a mobj's state and run its actions. True if the mobj is still present.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

while true
    if state == 0
        d.mo_state(mobj) = 0;
        P_RemoveMobj(d, mobj);
        ok = false;
        return;
    end

    st = state + 1;
    d.mo_state(mobj) = state;
    d.mo_tics(mobj) = d.st_tics(st);
    d.mo_sprite(mobj) = d.st_sprite(st);
    d.mo_frame(mobj) = d.st_frame(st);

    % Modified handling. Call action functions when the state is set.
    s = d.st_action(st);
    if s > 0
        d.actions{s}(d, mobj);
    end

    % The next state of st, whatever the action did to the mobj's state.
    state = d.st_nextstate(st);
    if d.mo_tics(mobj) ~= 0
        break;
    end
end
ok = true;
end
