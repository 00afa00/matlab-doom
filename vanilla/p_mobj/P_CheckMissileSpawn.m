function P_CheckMissileSpawn(d, th)
%P_CHECKMISSILESPAWN  Move a missile forward a bit and possibly explode it right there.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.mo_tics(th) = d.mo_tics(th) - bitand(P_Random(d), 3);
if d.mo_tics(th) < 1
    d.mo_tics(th) = 1;
end

% move a little forward so an angle can be computed if it immediately explodes
d.mo_x(th) = wrap32(d.mo_x(th) + floor(d.mo_momx(th) / 2));
d.mo_y(th) = wrap32(d.mo_y(th) + floor(d.mo_momy(th) / 2));
d.mo_z(th) = wrap32(d.mo_z(th) + floor(d.mo_momz(th) / 2));

if ~P_TryMove(d, th, d.mo_x(th), d.mo_y(th))
    P_ExplodeMissile(d, th);
end
end
