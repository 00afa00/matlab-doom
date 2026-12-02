function P_DamageMobj(d, target, inflictor, source, damage)
%P_DAMAGEMOBJ  Damages both enemies and players.
%   inflictor is the thing that caused the damage, creature or missile, can be 0 (slime, etc).
%   source is the thing to target after taking damage, creature or 0.
%   Source and inflictor are the same for melee attacks. Source can be 0 for slime,
%   barrel explosions and other environmental stuff.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if ~bitand(d.mo_flags(target), E.MF_SHOOTABLE)
    return;    % shouldn't happen...
end

if d.mo_health(target) <= 0
    return;
end

if bitand(d.mo_flags(target), E.MF_SKULLFLY)
    d.mo_momz(target) = 0;
    d.mo_momy(target) = 0;
    d.mo_momx(target) = 0;
end

p = d.mo_player(target);
if p > 0 && d.gameskill == E.sk_baby
    damage = floor(damage / 2);    % take half damage in trainer mode
end

% Some close combat weapons should not
% inflict thrust and push the victim out of reach,
% thus kick away unless using the chainsaw.
if inflictor > 0 ...
        && ~bitand(d.mo_flags(target), E.MF_NOCLIP) ...
        && (~source ...
            || ~d.mo_player(source) ...
            || d.pl_readyweapon(d.mo_player(source)) ~= E.wp_chainsaw)
    ang = R_PointToAngle2(d, d.mo_x(inflictor), d.mo_y(inflictor), ...
        d.mo_x(target), d.mo_y(target));

    % damage * (FRACUNIT >> 3) * 100 overflows an int for a telefrag's 10000.
    thrust = fix(wrap32(damage * 8192 * 100) / d.mi_mass(d.mo_type(target) + 1));

    % make fall forwards sometimes
    if damage < 40 ...
            && damage > d.mo_health(target) ...
            && wrap32(d.mo_z(target) - d.mo_z(inflictor)) > 64 * 65536 ...
            && bitand(P_Random(d), 1)
        ang = mod(ang + E.ANG180, 4294967296);
        thrust = wrap32(thrust * 4);
    end

    ang = floor(ang / 524288);
    d.mo_momx(target) = wrap32(d.mo_momx(target) + FixedMul(thrust, d.finecosine(ang + 1)));
    d.mo_momy(target) = wrap32(d.mo_momy(target) + FixedMul(thrust, d.finesine(ang + 1)));
end

% player specific
if p > 0
    % end of game hell hack
    if d.sec_special(d.ss_sector(d.mo_subsector(target))) == 11 ...
            && damage >= d.mo_health(target)
        damage = d.mo_health(target) - 1;
    end

    % Below certain threshold,
    % ignore damage in GOD mode, or with INVUL power.
    if damage < 1000 ...
            && (bitand(d.pl_cheats(p), E.CF_GODMODE) ...
                || d.pl_powers(p, E.pw_invulnerability + 1))
        return;
    end

    if d.pl_armortype(p)
        if d.pl_armortype(p) == 1
            saved = fix(damage / 3);
        else
            saved = fix(damage / 2);
        end

        if d.pl_armorpoints(p) <= saved
            % armor is used up
            saved = d.pl_armorpoints(p);
            d.pl_armortype(p) = 0;
        end
        d.pl_armorpoints(p) = d.pl_armorpoints(p) - saved;
        damage = damage - saved;
    end
    d.pl_health(p) = d.pl_health(p) - damage;    % mirror mobj health here for Dave
    if d.pl_health(p) < 0
        d.pl_health(p) = 0;
    end

    d.pl_attacker(p) = source;
    d.pl_damagecount(p) = d.pl_damagecount(p) + damage;    % add damage after armor / invuln

    if d.pl_damagecount(p) > 100
        d.pl_damagecount(p) = 100;    % teleport stomp does 10k points...
    end

    % C calls I_Tactile here, which does nothing in linuxdoom.
end

% do the damage
d.mo_health(target) = d.mo_health(target) - damage;
if d.mo_health(target) <= 0
    P_KillMobj(d, source, target);
    return;
end

type = d.mo_type(target);
if P_Random(d) < d.mi_painchance(type + 1) && ~bitand(d.mo_flags(target), E.MF_SKULLFLY)
    d.mo_flags(target) = bitor(d.mo_flags(target), E.MF_JUSTHIT);    % fight back!

    P_SetMobjState(d, target, d.mi_painstate(type + 1));
end

d.mo_reactiontime(target) = 0;    % we're awake now...

if (~d.mo_threshold(target) || d.mo_type(target) == E.MT_VILE) ...
        && source > 0 && source ~= target ...
        && d.mo_type(source) ~= E.MT_VILE
    % if not intent on another player,
    % chase after this one
    d.mo_target(target) = source;
    d.mo_threshold(target) = 100;    % BASETHRESHOLD
    if d.mo_state(target) == d.mi_spawnstate(type + 1) ...
            && d.mi_seestate(type + 1) ~= E.S_NULL
        P_SetMobjState(d, target, d.mi_seestate(type + 1));
    end
end
end
