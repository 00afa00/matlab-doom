function P_UseLines(d, p)
%P_USELINES  Looks for special lines in front of the player to activate.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
d.usething = d.pl_mo(p);

angle = floor(d.mo_angle(d.pl_mo(p)) / 524288);

x1 = d.mo_x(d.pl_mo(p));
y1 = d.mo_y(d.pl_mo(p));
x2 = wrap32(x1 + floor(E.USERANGE / 65536) * d.finecosine(angle + 1));
y2 = wrap32(y1 + floor(E.USERANGE / 65536) * d.finesine(angle + 1));

P_PathTraverse(d, x1, y1, x2, y2, E.PT_ADDLINES, @PTR_UseTraverse);
end

function r = PTR_UseTraverse(d, k)
%PTR_USETRAVERSE  Uses the first special line reached.
ln = d.ic_d(k);
if d.ln_special(ln) == 0
    P_LineOpening(d, ln);
    if d.openrange <= 0
        S_StartSound(d, d.usething, d.E.sfx_noway);

        % can't use through a wall
        r = false;
        return;
    end
    % not a special line, but keep checking
    r = true;
    return;
end

side = 0;
if P_PointOnLineSide(d, d.mo_x(d.usething), d.mo_y(d.usething), ln) == 1
    side = 1;
end

P_UseSpecialLine(d, d.usething, ln, side);

% can't use for than one special line in a row
r = false;
end
