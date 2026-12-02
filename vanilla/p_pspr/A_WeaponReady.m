function A_WeaponReady(d, p, psp)
%A_WEAPONREADY  The player can fire the weapon or change to another weapon at this time.
%   Follows after getting weapon up, or after previous attack/fire sequence.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
mo = d.pl_mo(p);

% get out of attack state
if d.mo_state(mo) == E.S_PLAY_ATK1 || d.mo_state(mo) == E.S_PLAY_ATK2
    P_SetMobjState(d, mo, E.S_PLAY);
end

if d.pl_readyweapon(p) == E.wp_chainsaw && d.psp_state(p, psp) == E.S_SAW
    S_StartSound(d, mo, E.sfx_sawidl);
end

% check for change
%  if player is dead, put the weapon away
if d.pl_pendingweapon(p) ~= E.wp_nochange || ~d.pl_health(p)
    % change weapon
    %  (pending weapon should allready be validated)
    newstate = d.wi_downstate(d.pl_readyweapon(p) + 1);
    P_SetPsprite(d, p, 1, newstate);
    return;
end

% check for fire
%  the missile launcher and bfg do not auto fire
if bitand(d.cmd_buttons(p), E.BT_ATTACK)
    if ~d.pl_attackdown(p) ...
            || (d.pl_readyweapon(p) ~= E.wp_missile && d.pl_readyweapon(p) ~= E.wp_bfg)
        d.pl_attackdown(p) = 1;
        P_FireWeapon(d, p);
        return;
    end
else
    d.pl_attackdown(p) = 0;
end

% bob the weapon based on movement speed
angle = bitand(128 * d.leveltime, E.FINEMASK);
d.psp_sx(p, psp) = 65536 + FixedMul(d.pl_bob(p), d.finecosine(angle + 1));
angle = bitand(angle, fix(E.FINEANGLES / 2) - 1);
d.psp_sy(p, psp) = 32 * 65536 + FixedMul(d.pl_bob(p), d.finesine(angle + 1));
end
