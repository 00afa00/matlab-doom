function P_ChangeSwitchTexture(d, line, useAgain)
%P_CHANGESWITCHTEXTURE  Change a wall switch's texture to its opposite.
%   Tell it if the switch is ok to use again (1 = yes, it's a button).

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

if ~useAgain
    d.ln_special(line) = 0;
end

sd = d.ln_sidenum(line, 1);
texTop = d.sd_toptexture(sd);
texMid = d.sd_midtexture(sd);
texBot = d.sd_bottomtexture(sd);

sound = E.sfx_swtchn;

% EXIT SWITCH?
if d.ln_special(line) == 11
    sound = E.sfx_swtchx;
end

for i = 0:d.numswitches * 2 - 1
    if d.switchlist(i + 1) == texTop
        buttonSound(d, sound);
        d.sd_toptexture(sd) = d.switchlist(bitxor(i, 1) + 1);

        if useAgain
            P_StartButton(d, line, E.top, d.switchlist(i + 1), E.BUTTONTIME);
        end

        return;
    else
        if d.switchlist(i + 1) == texMid
            buttonSound(d, sound);
            d.sd_midtexture(sd) = d.switchlist(bitxor(i, 1) + 1);

            if useAgain
                P_StartButton(d, line, E.middle, d.switchlist(i + 1), E.BUTTONTIME);
            end

            return;
        else
            if d.switchlist(i + 1) == texBot
                buttonSound(d, sound);
                d.sd_bottomtexture(sd) = d.switchlist(bitxor(i, 1) + 1);

                if useAgain
                    P_StartButton(d, line, E.bottom, d.switchlist(i + 1), E.BUTTONTIME);
                end

                return;
            end
        end
    end
end
end

function buttonSound(d, sound)
% C plays this from buttonlist[0].soundorg, whichever line that button belongs to.
% That pointer is NULL when the first button is not in use, which means no origin.
if d.btn_soundorg(1) > 0
    S_StartSector(d, d.btn_soundorg(1), sound);
else
    S_StartSound(d, 0, sound);
end
end
