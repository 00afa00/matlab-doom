function s = P_BoxOnLineSide(d, tmbox, ld)
%P_BOXONLINESIDE  Side 0 or 1 of an infinite line, or -1 if the box crosses it.
%   tmbox holds [top bottom left right].

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
type = d.ln_slopetype(ld);
if type == E.ST_HORIZONTAL
    v1y = d.vy(d.ln_v1(ld));
    p1 = double(tmbox(1) > v1y);
    p2 = double(tmbox(2) > v1y);
    if d.ln_dx(ld) < 0
        p1 = 1 - p1;
        p2 = 1 - p2;
    end
elseif type == E.ST_VERTICAL
    v1x = d.vx(d.ln_v1(ld));
    p1 = double(tmbox(4) < v1x);
    p2 = double(tmbox(3) < v1x);
    if d.ln_dy(ld) < 0
        p1 = 1 - p1;
        p2 = 1 - p2;
    end
elseif type == E.ST_POSITIVE
    p1 = P_PointOnLineSide(d, tmbox(3), tmbox(1), ld);
    p2 = P_PointOnLineSide(d, tmbox(4), tmbox(2), ld);
else    % ST_NEGATIVE
    p1 = P_PointOnLineSide(d, tmbox(4), tmbox(1), ld);
    p2 = P_PointOnLineSide(d, tmbox(3), tmbox(2), ld);
end
if p1 == p2
    s = p1;
else
    s = -1;
end
end
