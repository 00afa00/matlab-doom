function P_ArchiveWorld(d)
%P_ARCHIVEWORLD  Sectors, lines and sides. Heights and offsets lose their fractions, as in C.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:d.numsectors
    saveg_put(d, [floor(d.sec_floorheight(i) / 65536), floor(d.sec_ceilingheight(i) / 65536), ...
        d.sec_floorpic(i), d.sec_ceilingpic(i), d.sec_lightlevel(i), d.sec_special(i), d.sec_tag(i)]);
end
for i = 1:d.numlines
    saveg_put(d, [d.ln_flags(i), d.ln_special(i), d.ln_tag(i)]);
    for j = 1:2
        si = d.ln_sidenum(i, j);
        if si == 0
            continue;
        end
        saveg_put(d, [floor(d.sd_textureoffset(si) / 65536), floor(d.sd_rowoffset(si) / 65536), ...
            d.sd_toptexture(si), d.sd_bottomtexture(si), d.sd_midtexture(si)]);
    end
end
end
