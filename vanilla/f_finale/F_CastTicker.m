function F_CastTicker(d)
%F_CASTTICKER  One tic of the cast.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
d.casttics = d.casttics - 1;
if d.casttics > 0
    return;                                 % not time to change state yet
end

stopattack = false;
if d.st_tics(d.caststate + 1) == -1 || d.st_nextstate(d.caststate + 1) == E.S_NULL
    % switch from deathstate to next monster
    d.castnum = d.castnum + 1;
    d.castdeath = false;
    if d.castnum >= size(d.castorder, 1)
        d.castnum = 0;
    end
    type = d.castorder{d.castnum + 1, 2} + 1;
    if d.mi_seesound(type)
        S_StartSound(d, 0, d.mi_seesound(type));
    end
    d.caststate = d.mi_seestate(type);
    d.castframes = 0;
else
    % just advance to next state in animation
    if d.caststate == E.S_PLAY_ATK1
        stopattack = true;                  % Oh, gross hack!
    else
        st = d.st_nextstate(d.caststate + 1);
        d.caststate = st;
        d.castframes = d.castframes + 1;

        % sound hacks....
        switch st
            case E.S_PLAY_ATK1
                sfx = E.sfx_dshtgn;
            case E.S_POSS_ATK2
                sfx = E.sfx_pistol;
            case E.S_SPOS_ATK2
                sfx = E.sfx_shotgn;
            case E.S_VILE_ATK2
                sfx = E.sfx_vilatk;
            case E.S_SKEL_FIST2
                sfx = E.sfx_skeswg;
            case E.S_SKEL_FIST4
                sfx = E.sfx_skepch;
            case E.S_SKEL_MISS2
                sfx = E.sfx_skeatk;
            case {E.S_FATT_ATK8, E.S_FATT_ATK5, E.S_FATT_ATK2}
                sfx = E.sfx_firsht;
            case {E.S_CPOS_ATK2, E.S_CPOS_ATK3, E.S_CPOS_ATK4}
                sfx = E.sfx_shotgn;
            case E.S_TROO_ATK3
                sfx = E.sfx_claw;
            case E.S_SARG_ATK2
                sfx = E.sfx_sgtatk;
            case {E.S_BOSS_ATK2, E.S_BOS2_ATK2, E.S_HEAD_ATK2}
                sfx = E.sfx_firsht;
            case E.S_SKULL_ATK2
                sfx = E.sfx_sklatk;
            case {E.S_SPID_ATK2, E.S_SPID_ATK3}
                sfx = E.sfx_shotgn;
            case E.S_BSPI_ATK2
                sfx = E.sfx_plasma;
            case {E.S_CYBER_ATK2, E.S_CYBER_ATK4, E.S_CYBER_ATK6}
                sfx = E.sfx_rlaunc;
            case E.S_PAIN_ATK3
                sfx = E.sfx_sklatk;
            otherwise
                sfx = 0;
        end

        if sfx
            S_StartSound(d, 0, sfx);
        end
    end
end

type = d.castorder{d.castnum + 1, 2} + 1;
if ~stopattack
    if d.castframes == 12
        % go into attack frame
        d.castattacking = true;
        if d.castonmelee
            d.caststate = d.mi_meleestate(type);
        else
            d.caststate = d.mi_missilestate(type);
        end
        d.castonmelee = bitxor(d.castonmelee, 1);
        if d.caststate == E.S_NULL
            if d.castonmelee
                d.caststate = d.mi_meleestate(type);
            else
                d.caststate = d.mi_missilestate(type);
            end
        end
    end
    if d.castattacking && (d.castframes == 24 || d.caststate == d.mi_seestate(type))
        stopattack = true;
    end
end
if stopattack
    d.castattacking = false;
    d.castframes = 0;
    d.caststate = d.mi_seestate(type);
end

d.casttics = d.st_tics(d.caststate + 1);
if d.casttics == -1
    d.casttics = 15;
end
end
