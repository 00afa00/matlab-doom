function P_PlayerInSpecialSector(d, p)
%P_PLAYERINSPECIALSECTOR  Called every tic that the player origin is in a special sector.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
mo = d.pl_mo(p);
sector = d.ss_sector(d.mo_subsector(mo));

% Falling, not all the way down yet?
if d.mo_z(mo) ~= d.sec_floorheight(sector)
    return;
end

% Has hitten ground.
switch d.sec_special(sector)
    case 5
        % HELLSLIME DAMAGE
        if d.pl_powers(p, E.pw_ironfeet + 1) == 0
            if bitand(d.leveltime, 31) == 0
                P_DamageMobj(d, mo, 0, 0, 10);
            end
        end

    case 7
        % NUKAGE DAMAGE
        if d.pl_powers(p, E.pw_ironfeet + 1) == 0
            if bitand(d.leveltime, 31) == 0
                P_DamageMobj(d, mo, 0, 0, 5);
            end
        end

    case {16, ... % SUPER HELLSLIME DAMAGE
          4}      % STROBE HURT
        if d.pl_powers(p, E.pw_ironfeet + 1) == 0 || P_Random(d) < 5
            if bitand(d.leveltime, 31) == 0
                P_DamageMobj(d, mo, 0, 0, 20);
            end
        end

    case 9
        % SECRET SECTOR
        d.pl_secretcount(p) = d.pl_secretcount(p) + 1;
        d.sec_special(sector) = 0;

    case 11
        % EXIT SUPER DAMAGE! (for E1M8 finale)
        d.pl_cheats(p) = d.pl_cheats(p) - bitand(d.pl_cheats(p), E.CF_GODMODE);

        if bitand(d.leveltime, 31) == 0
            P_DamageMobj(d, mo, 0, 0, 20);
        end

        if d.pl_health(p) <= 10
            G_ExitLevel(d);
        end

    otherwise
        error('doom:P_PlayerInSpecialSector', 'P_PlayerInSpecialSector: unknown special %d', ...
            d.sec_special(sector));
end
end
