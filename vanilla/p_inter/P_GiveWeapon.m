function given = P_GiveWeapon(d, p, weapon, dropped)
%P_GIVEWEAPON  Give a weapon and its ammo. dropped is true, or nonzero, for a dropped one.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if d.netgame && d.deathmatch ~= 2 && ~dropped
    % leave placed weapons forever on net games
    if d.pl_weaponowned(p, weapon + 1)
        given = false;
        return;
    end

    d.pl_bonuscount(p) = d.pl_bonuscount(p) + 6;    % BONUSADD
    d.pl_weaponowned(p, weapon + 1) = 1;

    if d.deathmatch
        P_GiveAmmo(d, p, d.wi_ammo(weapon + 1), 5);
    else
        P_GiveAmmo(d, p, d.wi_ammo(weapon + 1), 2);
    end
    d.pl_pendingweapon(p) = weapon;

    if p == d.consoleplayer
        S_StartSound(d, 0, E.sfx_wpnup);
    end
    given = false;
    return;
end

if d.wi_ammo(weapon + 1) ~= E.am_noammo
    % give one clip with a dropped weapon,
    % two clips with a found weapon
    if dropped
        gaveammo = P_GiveAmmo(d, p, d.wi_ammo(weapon + 1), 1);
    else
        gaveammo = P_GiveAmmo(d, p, d.wi_ammo(weapon + 1), 2);
    end
else
    gaveammo = false;
end

if d.pl_weaponowned(p, weapon + 1)
    gaveweapon = false;
else
    gaveweapon = true;
    d.pl_weaponowned(p, weapon + 1) = 1;
    d.pl_pendingweapon(p) = weapon;
end

given = gaveweapon || gaveammo;
end
