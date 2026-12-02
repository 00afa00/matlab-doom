function A_Look(d, actor)
%A_LOOK  Stay in state until a player is sighted.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
info = d.mo_type(actor) + 1;

d.mo_threshold(actor) = 0;      % any shot will wake up
targ = d.sec_soundtarget(d.ss_sector(d.mo_subsector(actor)));

seeyou = false;
if targ > 0 && bitand(d.mo_flags(targ), E.MF_SHOOTABLE)
    d.mo_target(actor) = targ;

    if bitand(d.mo_flags(actor), E.MF_AMBUSH)
        if P_CheckSight(d, actor, d.mo_target(actor))
            seeyou = true;
        end
    else
        seeyou = true;
    end
end

if ~seeyou
    if ~P_LookForPlayers(d, actor, false)
        return;
    end
end

% go into chase state
% seeyou:
if d.mi_seesound(info)
    switch d.mi_seesound(info)
        case {E.sfx_posit1, E.sfx_posit2, E.sfx_posit3}
            sound = E.sfx_posit1 + mod(P_Random(d), 3);

        case {E.sfx_bgsit1, E.sfx_bgsit2}
            sound = E.sfx_bgsit1 + mod(P_Random(d), 2);

        otherwise
            sound = d.mi_seesound(info);
    end

    if d.mo_type(actor) == E.MT_SPIDER || d.mo_type(actor) == E.MT_CYBORG
        % full volume
        S_StartSound(d, 0, sound);
    else
        S_StartSound(d, actor, sound);
    end
end

P_SetMobjState(d, actor, d.mi_seestate(info));
end
