function given = P_GiveAmmo(d, p, ammo, num)
%P_GIVEAMMO  Num is the number of clip loads, not the individual count (0 = 1/2 clip).
%   Returns false if the ammo can't be picked up at all.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if ammo == E.am_noammo
    given = false;
    return;
end

if ammo < 0 || ammo > E.NUMAMMO
    error('doom:P_GiveAmmo', 'P_GiveAmmo: bad type %i', ammo);
end

if d.pl_ammo(p, ammo + 1) == d.pl_maxammo(p, ammo + 1)
    given = false;
    return;
end

if num
    num = num * d.clipammo_table(ammo + 1);
else
    num = fix(d.clipammo_table(ammo + 1) / 2);
end

if d.gameskill == E.sk_baby || d.gameskill == E.sk_nightmare
    % give double ammo in trainer mode,
    % you'll need in nightmare
    num = num * 2;
end

oldammo = d.pl_ammo(p, ammo + 1);
d.pl_ammo(p, ammo + 1) = d.pl_ammo(p, ammo + 1) + num;

if d.pl_ammo(p, ammo + 1) > d.pl_maxammo(p, ammo + 1)
    d.pl_ammo(p, ammo + 1) = d.pl_maxammo(p, ammo + 1);
end

% If non zero ammo,
% don't change up weapons,
% player was lower on purpose.
if oldammo
    given = true;
    return;
end

% We were down to zero,
% so select a new weapon.
% Preferences are not user selectable.
switch ammo
    case E.am_clip
        if d.pl_readyweapon(p) == E.wp_fist
            if d.pl_weaponowned(p, E.wp_chaingun + 1)
                d.pl_pendingweapon(p) = E.wp_chaingun;
            else
                d.pl_pendingweapon(p) = E.wp_pistol;
            end
        end

    case E.am_shell
        if d.pl_readyweapon(p) == E.wp_fist || d.pl_readyweapon(p) == E.wp_pistol
            if d.pl_weaponowned(p, E.wp_shotgun + 1)
                d.pl_pendingweapon(p) = E.wp_shotgun;
            end
        end

    case E.am_cell
        if d.pl_readyweapon(p) == E.wp_fist || d.pl_readyweapon(p) == E.wp_pistol
            if d.pl_weaponowned(p, E.wp_plasma + 1)
                d.pl_pendingweapon(p) = E.wp_plasma;
            end
        end

    case E.am_misl
        if d.pl_readyweapon(p) == E.wp_fist
            if d.pl_weaponowned(p, E.wp_missile + 1)
                d.pl_pendingweapon(p) = E.wp_missile;
            end
        end
end

given = true;
end
