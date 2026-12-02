function P_UpdateSpecials(d)
%P_UPDATESPECIALS  Animate planes, scroll walls, etc.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% LEVEL TIMER
if d.levelTimer == true
    d.levelTimeCount = d.levelTimeCount - 1;
    if d.levelTimeCount == 0
        G_ExitLevel(d);
    end
end

% ANIMATE FLATS AND TEXTURES GLOBALLY
for k = 1:d.lastanim
    basepic = d.anim_basepic(k);
    numpics = d.anim_numpics(k);
    for i = basepic : basepic + numpics - 1
        pic = basepic + rem(fix(d.leveltime / d.anim_speed(k)) + i, numpics);
        if d.anim_istexture(k)
            d.texturetranslation(i + 1) = pic;
        else
            d.flattranslation(i + 1) = pic;
        end
    end
end

% ANIMATE LINE SPECIALS
for i = 0:d.numlinespecials - 1
    line = d.linespeciallist(i + 1);
    switch d.ln_special(line)
        case 48
            % EFFECT FIRSTCOL SCROLL +
            sd = d.ln_sidenum(line, 1);
            d.sd_textureoffset(sd) = wrap32(d.sd_textureoffset(sd) + 65536);
    end
end

% DO BUTTONS
for i = 1:E.MAXBUTTONS
    if d.btn_btimer(i) ~= 0
        d.btn_btimer(i) = d.btn_btimer(i) - 1;
        if d.btn_btimer(i) == 0
            sd = d.ln_sidenum(d.btn_line(i), 1);
            switch d.btn_where(i)
                case E.top
                    d.sd_toptexture(sd) = d.btn_btexture(i);

                case E.middle
                    d.sd_midtexture(sd) = d.btn_btexture(i);

                case E.bottom
                    d.sd_bottomtexture(sd) = d.btn_btexture(i);
            end
            % C passes &buttonlist[i].soundorg, the field's address and not the sector's origin.
            S_StartSound(d, S_ButtonOrigin(i), E.sfx_swtchn);
            d.btn_line(i) = 0;
            d.btn_where(i) = 0;
            d.btn_btexture(i) = 0;
            d.btn_btimer(i) = 0;
            d.btn_soundorg(i) = 0;
        end
    end
end
end
