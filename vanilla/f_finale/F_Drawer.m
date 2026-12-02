function F_Drawer(d)
%F_DRAWER  Text, the end picture, or the cast.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.finalestage == 2
    F_CastDrawer(d);
    return;
end

if d.finalestage == 0
    F_TextWrite(d);
else
    switch d.gameepisode
        case 1
            if strcmp(d.gamemode, 'retail')
                V_DrawPatch(d, 0, 0, 0, 'CREDIT');
            else
                V_DrawPatch(d, 0, 0, 0, 'HELP2');
            end
        case 2
            V_DrawPatch(d, 0, 0, 0, 'VICTORY2');
        case 3
            F_BunnyScroll(d);
        case 4
            V_DrawPatch(d, 0, 0, 0, 'ENDPIC');
    end
end
end

function F_BunnyScroll(d)
p1 = W_CacheLumpName(d, 'PFUB2');
p2 = W_CacheLumpName(d, 'PFUB1');

scrolled = 320 - fix((d.finalecount - 230) / 2);
if scrolled > 320
    scrolled = 320;
end
if scrolled < 0
    scrolled = 0;
end

for x = 0:319
    if x + scrolled < 320
        F_DrawPatchCol(d, x, p1, x + scrolled);
    else
        F_DrawPatchCol(d, x, p2, x + scrolled - 320);
    end
end

if d.finalecount < 1130
    return;
end
if d.finalecount < 1180
    V_DrawPatch(d, fix((320 - 13 * 8) / 2), fix((200 - 8 * 8) / 2), 0, 'END0');
    d.laststage = 0;
    return;
end

stage = fix((d.finalecount - 1180) / 5);
if stage > 6
    stage = 6;
end
if stage > d.laststage
    S_StartSound(d, 0, d.E.sfx_pistol);
    d.laststage = stage;
end

V_DrawPatch(d, fix((320 - 13 * 8) / 2), fix((200 - 8 * 8) / 2), 0, sprintf('END%d', stage));
end

function F_DrawPatchCol(d, x, patch, col)
% Step through the posts of a column of the raw picture.
at = double(typecast(patch(9 + 4 * col : 12 + 4 * col), 'int32')) + 1;
while patch(at) ~= 255
    top = double(patch(at));
    count = double(patch(at + 1));
    d.scr0(top + 1 : top + count, x + 1) = patch(at + 3 : at + 2 + count);
    at = at + count + 4;
end
end
