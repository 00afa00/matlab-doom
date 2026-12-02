function P_CalcSwing(d, p)
%P_CALCSWING  Weapon swing from the bob. Nothing in Doom calls this, as in C.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

swing = d.pl_bob(p);

angle = bitand(fix(d.E.FINEANGLES / 70) * d.leveltime, d.E.FINEMASK);
d.swingx = FixedMul(swing, d.finesine(angle + 1));

angle = bitand(fix(d.E.FINEANGLES / 70) * d.leveltime + fix(d.E.FINEANGLES / 2), d.E.FINEMASK);
d.swingy = wrap32(-FixedMul(d.swingx, d.finesine(angle + 1)));
end
