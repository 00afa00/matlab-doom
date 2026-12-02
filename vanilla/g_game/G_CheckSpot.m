function ok = G_CheckSpot(d, p, spot)
%G_CHECKSPOT  False if a player cannot respawn at a spot because something is there.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.pl_mo(p) == 0
    % The first spawn of a level, before corpses.
    for i = 1:p - 1
        if d.mo_x(d.pl_mo(i)) == spot(1) * 65536 && d.mo_y(d.pl_mo(i)) == spot(2) * 65536
            ok = false;
            return;
        end
    end
    ok = true;
    return;
end
x = spot(1) * 65536;
y = spot(2) * 65536;
if ~P_CheckPosition(d, d.pl_mo(p), x, y)
    ok = false;
    return;
end
% Flush an old corpse if needed.
if d.bodyqueslot >= 32
    P_RemoveMobj(d, d.bodyque(mod(d.bodyqueslot, 32) + 1));
end
d.bodyque(mod(d.bodyqueslot, 32) + 1) = d.pl_mo(p);
d.bodyqueslot = d.bodyqueslot + 1;
% Spawn a teleport fog.
ss = R_PointInSubsector(d, x, y);
an = floor(mod(d.E.ANG45 * fix(spot(3) / 45), 4294967296) / 524288);
mo = P_SpawnMobj(d, x + 20 * d.finecosine(an + 1), y + 20 * d.finesine(an + 1), ...
    d.sec_floorheight(d.ss_sector(ss)), d.E.MT_TFOG);
if d.pl_viewz(d.consoleplayer) ~= 1
    S_StartSound(d, mo, d.E.sfx_telept);
end
ok = true;
end
