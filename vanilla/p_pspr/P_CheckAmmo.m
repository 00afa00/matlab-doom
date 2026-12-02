function ok = P_CheckAmmo(d, p)
%P_CHECKAMMO  True if there is enough ammo to shoot. If not, selects the next weapon to use.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
ammo = d.wi_ammo(d.pl_readyweapon(p) + 1);

% Minimal amount for one shot varies.
if d.pl_readyweapon(p) == E.wp_bfg
    count = 40;    % BFGCELLS
elseif d.pl_readyweapon(p) == E.wp_supershotgun
    count = 2;     % Double barrel.
else
    count = 1;     % Regular.
end

% Some do not need ammunition anyway.
% Return if current ammunition sufficient.
if ammo == E.am_noammo || d.pl_ammo(p, ammo + 1) >= count
    ok = true;
    return;
end

% Out of ammo, pick a weapon to change to.
% Preferences are set here.
while true
    if d.pl_weaponowned(p, E.wp_plasma + 1) ...
            && d.pl_ammo(p, E.am_cell + 1) ...
            && ~strcmp(d.gamemode, 'shareware')
        d.pl_pendingweapon(p) = E.wp_plasma;
    elseif d.pl_weaponowned(p, E.wp_supershotgun + 1) ...
            && d.pl_ammo(p, E.am_shell + 1) > 2 ...
            && strcmp(d.gamemode, 'commercial')
        d.pl_pendingweapon(p) = E.wp_supershotgun;
    elseif d.pl_weaponowned(p, E.wp_chaingun + 1) ...
            && d.pl_ammo(p, E.am_clip + 1)
        d.pl_pendingweapon(p) = E.wp_chaingun;
    elseif d.pl_weaponowned(p, E.wp_shotgun + 1) ...
            && d.pl_ammo(p, E.am_shell + 1)
        d.pl_pendingweapon(p) = E.wp_shotgun;
    elseif d.pl_ammo(p, E.am_clip + 1)
        d.pl_pendingweapon(p) = E.wp_pistol;
    elseif d.pl_weaponowned(p, E.wp_chainsaw + 1)
        d.pl_pendingweapon(p) = E.wp_chainsaw;
    elseif d.pl_weaponowned(p, E.wp_missile + 1) ...
            && d.pl_ammo(p, E.am_misl + 1)
        d.pl_pendingweapon(p) = E.wp_missile;
    elseif d.pl_weaponowned(p, E.wp_bfg + 1) ...
            && d.pl_ammo(p, E.am_cell + 1) > 40 ...
            && ~strcmp(d.gamemode, 'shareware')
        d.pl_pendingweapon(p) = E.wp_bfg;
    else
        % If everything fails.
        d.pl_pendingweapon(p) = E.wp_fist;
    end

    if d.pl_pendingweapon(p) ~= E.wp_nochange
        break;
    end
end

% Now set appropriate weapon overlay.
P_SetPsprite(d, p, 1, d.wi_downstate(d.pl_readyweapon(p) + 1));

ok = false;
end
