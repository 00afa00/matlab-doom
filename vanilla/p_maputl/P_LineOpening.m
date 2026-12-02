function P_LineOpening(d, ln)
%P_LINEOPENING  Sets opentop and openbottom to the window through a two sided line.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.ln_sidenum(ln, 2) == 0
    % single sided line: the other globals keep their old values
    d.openrange = 0;
    return;
end
front = d.ln_frontsector(ln);
back = d.ln_backsector(ln);
if d.sec_ceilingheight(front) < d.sec_ceilingheight(back)
    d.opentop = d.sec_ceilingheight(front);
else
    d.opentop = d.sec_ceilingheight(back);
end
if d.sec_floorheight(front) > d.sec_floorheight(back)
    d.openbottom = d.sec_floorheight(front);
    d.lowfloor = d.sec_floorheight(back);
else
    d.openbottom = d.sec_floorheight(back);
    d.lowfloor = d.sec_floorheight(front);
end
d.openrange = wrap32(d.opentop - d.openbottom);
end
