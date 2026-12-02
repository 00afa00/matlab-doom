function P_PlayerThink(d, p)
%P_PLAYERTHINK  One tic of a player: movement, weapon change, use, psprites and powers.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
mo = d.pl_mo(p);

% fixme: do this in the cheat code
if bitand(d.pl_cheats(p), E.CF_NOCLIP)
    d.mo_flags(mo) = bitor(d.mo_flags(mo), E.MF_NOCLIP);
else
    d.mo_flags(mo) = d.mo_flags(mo) - bitand(d.mo_flags(mo), E.MF_NOCLIP);
end

% chain saw run forward
if bitand(d.mo_flags(mo), E.MF_JUSTATTACKED)
    d.cmd_angleturn(p) = 0;
    d.cmd_forwardmove(p) = fix(51200 / 512);    % 0xc800 / 512
    d.cmd_sidemove(p) = 0;
    d.mo_flags(mo) = d.mo_flags(mo) - bitand(d.mo_flags(mo), E.MF_JUSTATTACKED);
end

if d.pl_playerstate(p) == E.PST_DEAD
    P_DeathThink(d, p);
    return;
end

% Move around.
% Reactiontime is used to prevent movement
%  for a bit after a teleport.
if d.mo_reactiontime(mo)
    d.mo_reactiontime(mo) = d.mo_reactiontime(mo) - 1;
else
    P_MovePlayer(d, p);
end

P_CalcHeight(d, p);

if d.sec_special(d.ss_sector(d.mo_subsector(mo)))
    P_PlayerInSpecialSector(d, p);
end

% Check for weapon change.

% A special event has no other buttons.
if bitand(d.cmd_buttons(p), E.BT_SPECIAL)
    d.cmd_buttons(p) = 0;
end

if bitand(d.cmd_buttons(p), E.BT_CHANGE)
    % The actual changing of the weapon is done
    %  when the weapon psprite can do it
    %  (read: not in the middle of an attack).
    newweapon = floor(bitand(d.cmd_buttons(p), E.BT_WEAPONMASK) / 2^E.BT_WEAPONSHIFT);

    if newweapon == E.wp_fist ...
            && d.pl_weaponowned(p, E.wp_chainsaw + 1) ...
            && ~(d.pl_readyweapon(p) == E.wp_chainsaw ...
                 && d.pl_powers(p, E.pw_strength + 1))
        newweapon = E.wp_chainsaw;
    end

    if strcmp(d.gamemode, 'commercial') ...
            && newweapon == E.wp_shotgun ...
            && d.pl_weaponowned(p, E.wp_supershotgun + 1) ...
            && d.pl_readyweapon(p) ~= E.wp_supershotgun
        newweapon = E.wp_supershotgun;
    end

    if d.pl_weaponowned(p, newweapon + 1) ...
            && newweapon ~= d.pl_readyweapon(p)
        % Do not go to plasma or BFG in shareware,
        %  even if cheated.
        if (newweapon ~= E.wp_plasma && newweapon ~= E.wp_bfg) ...
                || ~strcmp(d.gamemode, 'shareware')
            d.pl_pendingweapon(p) = newweapon;
        end
    end
end

% check for use
if bitand(d.cmd_buttons(p), E.BT_USE)
    if ~d.pl_usedown(p)
        P_UseLines(d, p);
        d.pl_usedown(p) = 1;
    end
else
    d.pl_usedown(p) = 0;
end

% cycle psprites
P_MovePsprites(d, p);

% Counters, time dependend power ups.

% Strength counts up to diminish fade.
if d.pl_powers(p, E.pw_strength + 1)
    d.pl_powers(p, E.pw_strength + 1) = d.pl_powers(p, E.pw_strength + 1) + 1;
end

if d.pl_powers(p, E.pw_invulnerability + 1)
    d.pl_powers(p, E.pw_invulnerability + 1) = d.pl_powers(p, E.pw_invulnerability + 1) - 1;
end

if d.pl_powers(p, E.pw_invisibility + 1)
    d.pl_powers(p, E.pw_invisibility + 1) = d.pl_powers(p, E.pw_invisibility + 1) - 1;
    if ~d.pl_powers(p, E.pw_invisibility + 1)
        d.mo_flags(mo) = d.mo_flags(mo) - bitand(d.mo_flags(mo), E.MF_SHADOW);
    end
end

if d.pl_powers(p, E.pw_infrared + 1)
    d.pl_powers(p, E.pw_infrared + 1) = d.pl_powers(p, E.pw_infrared + 1) - 1;
end

if d.pl_powers(p, E.pw_ironfeet + 1)
    d.pl_powers(p, E.pw_ironfeet + 1) = d.pl_powers(p, E.pw_ironfeet + 1) - 1;
end

if d.pl_damagecount(p)
    d.pl_damagecount(p) = d.pl_damagecount(p) - 1;
end

if d.pl_bonuscount(p)
    d.pl_bonuscount(p) = d.pl_bonuscount(p) - 1;
end

% Handling colormaps.
if d.pl_powers(p, E.pw_invulnerability + 1)
    if d.pl_powers(p, E.pw_invulnerability + 1) > 4 * 32 ...
            || bitand(d.pl_powers(p, E.pw_invulnerability + 1), 8)
        d.pl_fixedcolormap(p) = 32;    % INVERSECOLORMAP
    else
        d.pl_fixedcolormap(p) = 0;
    end
elseif d.pl_powers(p, E.pw_infrared + 1)
    if d.pl_powers(p, E.pw_infrared + 1) > 4 * 32 ...
            || bitand(d.pl_powers(p, E.pw_infrared + 1), 8)
        % almost full bright
        d.pl_fixedcolormap(p) = 1;
    else
        d.pl_fixedcolormap(p) = 0;
    end
else
    d.pl_fixedcolormap(p) = 0;
end
end

%% ======================= Movement =======================
function P_Thrust(d, p, angle, move)
%P_THRUST  Moves the given origin along a given angle.
mo = d.pl_mo(p);
angle = floor(angle / 524288);

d.mo_momx(mo) = wrap32(d.mo_momx(mo) + FixedMul(move, d.finecosine(angle + 1)));
d.mo_momy(mo) = wrap32(d.mo_momy(mo) + FixedMul(move, d.finesine(angle + 1)));
end

function P_CalcHeight(d, p)
%P_CALCHEIGHT  Calculate the walking / running height adjustment.
E = d.E;
mo = d.pl_mo(p);

% Regular movement bobbing
% (needs to be calculated for gun swing
% even if not on ground)
d.pl_bob(p) = wrap32(FixedMul(d.mo_momx(mo), d.mo_momx(mo)) ...
    + FixedMul(d.mo_momy(mo), d.mo_momy(mo)));

d.pl_bob(p) = floor(d.pl_bob(p) / 4);

if d.pl_bob(p) > 1048576    % MAXBOB, 16 pixels of bob
    d.pl_bob(p) = 1048576;
end

if bitand(d.pl_cheats(p), E.CF_NOMOMENTUM) || ~d.onground
    d.pl_viewz(p) = wrap32(d.mo_z(mo) + E.VIEWHEIGHT);

    if d.pl_viewz(p) > wrap32(d.mo_ceilingz(mo) - 4 * 65536)
        d.pl_viewz(p) = wrap32(d.mo_ceilingz(mo) - 4 * 65536);
    end

    d.pl_viewz(p) = wrap32(d.mo_z(mo) + d.pl_viewheight(p));
    return;
end

angle = bitand(fix(E.FINEANGLES / 20) * d.leveltime, E.FINEMASK);
bob = FixedMul(fix(d.pl_bob(p) / 2), d.finesine(angle + 1));

% move viewheight
if d.pl_playerstate(p) == E.PST_LIVE
    d.pl_viewheight(p) = d.pl_viewheight(p) + d.pl_deltaviewheight(p);

    if d.pl_viewheight(p) > E.VIEWHEIGHT
        d.pl_viewheight(p) = E.VIEWHEIGHT;
        d.pl_deltaviewheight(p) = 0;
    end

    if d.pl_viewheight(p) < fix(E.VIEWHEIGHT / 2)
        d.pl_viewheight(p) = fix(E.VIEWHEIGHT / 2);
        if d.pl_deltaviewheight(p) <= 0
            d.pl_deltaviewheight(p) = 1;
        end
    end

    if d.pl_deltaviewheight(p)
        d.pl_deltaviewheight(p) = d.pl_deltaviewheight(p) + 16384;    % FRACUNIT / 4
        if ~d.pl_deltaviewheight(p)
            d.pl_deltaviewheight(p) = 1;
        end
    end
end
d.pl_viewz(p) = wrap32(d.mo_z(mo) + d.pl_viewheight(p) + bob);

if d.pl_viewz(p) > wrap32(d.mo_ceilingz(mo) - 4 * 65536)
    d.pl_viewz(p) = wrap32(d.mo_ceilingz(mo) - 4 * 65536);
end
end

function P_MovePlayer(d, p)
%P_MOVEPLAYER  Turn and thrust from the player's ticcmd.
E = d.E;
mo = d.pl_mo(p);

d.mo_angle(mo) = mod(d.mo_angle(mo) + d.cmd_angleturn(p) * 65536, 4294967296);

% Do not let the player control movement
%  if not onground.
d.onground = d.mo_z(mo) <= d.mo_floorz(mo);

if d.cmd_forwardmove(p) && d.onground
    P_Thrust(d, p, d.mo_angle(mo), d.cmd_forwardmove(p) * 2048);
end

if d.cmd_sidemove(p) && d.onground
    P_Thrust(d, p, mod(d.mo_angle(mo) - E.ANG90, 4294967296), d.cmd_sidemove(p) * 2048);
end

if (d.cmd_forwardmove(p) || d.cmd_sidemove(p)) && d.mo_state(mo) == E.S_PLAY
    P_SetMobjState(d, mo, E.S_PLAY_RUN1);
end
end

function P_DeathThink(d, p)
%P_DEATHTHINK  Fall on your face when dying. Decrease POV height to floor height.
E = d.E;
mo = d.pl_mo(p);
ANG5 = fix(E.ANG90 / 18);

P_MovePsprites(d, p);

% fall to the ground
if d.pl_viewheight(p) > 6 * 65536
    d.pl_viewheight(p) = d.pl_viewheight(p) - 65536;
end

if d.pl_viewheight(p) < 6 * 65536
    d.pl_viewheight(p) = 6 * 65536;
end

d.pl_deltaviewheight(p) = 0;
d.onground = d.mo_z(mo) <= d.mo_floorz(mo);
P_CalcHeight(d, p);

if d.pl_attacker(p) && d.pl_attacker(p) ~= mo
    attacker = d.pl_attacker(p);
    angle = R_PointToAngle2(d, d.mo_x(mo), d.mo_y(mo), d.mo_x(attacker), d.mo_y(attacker));

    delta = mod(angle - d.mo_angle(mo), 4294967296);

    if delta < ANG5 || delta > 4294967296 - ANG5
        % Looking at killer,
        %  so fade damage flash down.
        d.mo_angle(mo) = angle;

        if d.pl_damagecount(p)
            d.pl_damagecount(p) = d.pl_damagecount(p) - 1;
        end
    elseif delta < E.ANG180
        d.mo_angle(mo) = mod(d.mo_angle(mo) + ANG5, 4294967296);
    else
        d.mo_angle(mo) = mod(d.mo_angle(mo) - ANG5, 4294967296);
    end
elseif d.pl_damagecount(p)
    d.pl_damagecount(p) = d.pl_damagecount(p) - 1;
end

if bitand(d.cmd_buttons(p), E.BT_USE)
    d.pl_playerstate(p) = E.PST_REBORN;
end
end
