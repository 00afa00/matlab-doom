function P_UnArchiveWorld(d)
%P_UNARCHIVEWORLD  Read sectors, lines and sides back.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:d.numsectors
    v = saveg_get(d, 7);
    d.sec_floorheight(i) = v(1) * 65536;
    d.sec_ceilingheight(i) = v(2) * 65536;
    d.sec_floorpic(i) = v(3);
    d.sec_ceilingpic(i) = v(4);
    d.sec_lightlevel(i) = v(5);
    d.sec_special(i) = v(6);
    d.sec_tag(i) = v(7);
    d.sec_specialdata(i) = 0;
    d.sec_soundtarget(i) = 0;
end
for i = 1:d.numlines
    v = saveg_get(d, 3);
    d.ln_flags(i) = v(1);
    d.ln_special(i) = v(2);
    d.ln_tag(i) = v(3);
    for j = 1:2
        si = d.ln_sidenum(i, j);
        if si == 0
            continue;
        end
        v = saveg_get(d, 5);
        d.sd_textureoffset(si) = v(1) * 65536;
        d.sd_rowoffset(si) = v(2) * 65536;
        d.sd_toptexture(si) = v(3);
        d.sd_bottomtexture(si) = v(4);
        d.sd_midtexture(si) = v(5);
    end
end
end
