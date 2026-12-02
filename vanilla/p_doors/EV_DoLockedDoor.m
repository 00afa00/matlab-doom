function rtn = EV_DoLockedDoor(d, line, type, thing)
%EV_DOLOCKEDDOOR  Move a locked door up/down.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
p = d.mo_player(thing);

if p == 0
    rtn = 0;
    return;
end

switch d.ln_special(line)
    case {99, 133} % Blue Lock
        if p == 0
            rtn = 0;
            return;
        end
        if d.pl_cards(p, E.it_bluecard + 1) == 0 && d.pl_cards(p, E.it_blueskull + 1) == 0
            d.pl_message{p} = 'You need a blue key to activate this object'; % PD_BLUEO
            S_StartSound(d, 0, E.sfx_oof);
            rtn = 0;
            return;
        end

    case {134, 135} % Red Lock
        if p == 0
            rtn = 0;
            return;
        end
        if d.pl_cards(p, E.it_redcard + 1) == 0 && d.pl_cards(p, E.it_redskull + 1) == 0
            d.pl_message{p} = 'You need a red key to activate this object'; % PD_REDO
            S_StartSound(d, 0, E.sfx_oof);
            rtn = 0;
            return;
        end

    case {136, 137} % Yellow Lock
        if p == 0
            rtn = 0;
            return;
        end
        if d.pl_cards(p, E.it_yellowcard + 1) == 0 && d.pl_cards(p, E.it_yellowskull + 1) == 0
            d.pl_message{p} = 'You need a yellow key to activate this object'; % PD_YELLOWO
            S_StartSound(d, 0, E.sfx_oof);
            rtn = 0;
            return;
        end
end

rtn = EV_DoDoor(d, line, type);
end
