function M_Init(d)
%M_INIT  Set up the menus and the font they use.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
d.menus = M_Menus(d);
d.currentMenu = 'MainDef';
d.menuactive = false;
d.itemOn = d.menus.MainDef.lastOn;
d.whichSkull = 0;
d.skullAnimCounter = 10;
d.screenSize = d.screenblocks - 3;
d.messageToPrint = 0;
d.messageString = '';
d.messageLastMenuActive = d.menuactive;
d.quickSaveSlot = -1;

% The hu_font's pictures: C's menu uses what HU_Init loads, the same lumps.
d.m_fontlump = zeros(1, E.HU_FONTSIZE);
d.m_fontwidth = zeros(1, E.HU_FONTSIZE);
for i = 0:E.HU_FONTSIZE - 1
    p = W_PatchHeader(d, sprintf('STCFN%03d', E.HU_FONTSTART + i));
    d.m_fontlump(i + 1) = p.lump;
    d.m_fontwidth(i + 1) = p.width;
    if i == 0
        d.m_fontheight = p.height;
    end
end

% Here we could catch other version dependencies, like HELP1/2, and four episodes.
switch d.gamemode
    case 'commercial'
        % This is used because DOOM 2 had only one HELP page. I use CREDIT as second page now,
        % but kept this hack for educational purposes.
        d.menus.MainDef.menuitems(5) = d.menus.MainDef.menuitems(6);
        d.menus.MainDef.numitems = d.menus.MainDef.numitems - 1;
        d.menus.MainDef.y = d.menus.MainDef.y + 8;
        d.menus.NewDef.prevMenu = 'MainDef';
        d.menus.ReadDef1.routine = @M_DrawReadThis1;
        d.menus.ReadDef1.x = 330;
        d.menus.ReadDef1.y = 165;
        d.menus.ReadDef1.menuitems(1).routine = @M_FinishReadThis;
    case {'shareware', 'registered'}
        % Episode 2 and 3 are handled, branching to an ad screen.
        % We need to remove the fourth episode.
        d.menus.EpiDef.numitems = d.menus.EpiDef.numitems - 1;
end
end
