function P_UnArchivePlayers(d)
%P_UNARCHIVEPLAYERS  Read the players back.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:4
    if ~d.playeringame(i)
        continue;
    end
    d.pl_playerstate(i) = saveg_get(d, 1);
    d.cmd_forwardmove(i) = saveg_get(d, 1);
    d.cmd_sidemove(i) = saveg_get(d, 1);
    d.cmd_angleturn(i) = saveg_get(d, 1);
    d.cmd_chatchar(i) = saveg_get(d, 1);
    d.cmd_buttons(i) = saveg_get(d, 1);
    d.pl_viewz(i) = saveg_get(d, 1);
    d.pl_viewheight(i) = saveg_get(d, 1);
    d.pl_deltaviewheight(i) = saveg_get(d, 1);
    d.pl_bob(i) = saveg_get(d, 1);
    d.pl_health(i) = saveg_get(d, 1);
    d.pl_armorpoints(i) = saveg_get(d, 1);
    d.pl_armortype(i) = saveg_get(d, 1);
    d.pl_powers(i, :) = saveg_get(d, 6);
    d.pl_cards(i, :) = saveg_get(d, 6);
    d.pl_backpack(i) = saveg_get(d, 1);
    d.pl_frags(i, :) = saveg_get(d, 4);
    d.pl_readyweapon(i) = saveg_get(d, 1);
    d.pl_pendingweapon(i) = saveg_get(d, 1);
    d.pl_weaponowned(i, :) = saveg_get(d, 9);
    d.pl_ammo(i, :) = saveg_get(d, 4);
    d.pl_maxammo(i, :) = saveg_get(d, 4);
    d.pl_attackdown(i) = saveg_get(d, 1);
    d.pl_usedown(i) = saveg_get(d, 1);
    d.pl_cheats(i) = saveg_get(d, 1);
    d.pl_refire(i) = saveg_get(d, 1);
    d.pl_killcount(i) = saveg_get(d, 1);
    d.pl_itemcount(i) = saveg_get(d, 1);
    d.pl_secretcount(i) = saveg_get(d, 1);
    d.pl_damagecount(i) = saveg_get(d, 1);
    d.pl_bonuscount(i) = saveg_get(d, 1);
    d.pl_extralight(i) = saveg_get(d, 1);
    d.pl_fixedcolormap(i) = saveg_get(d, 1);
    d.pl_colormap(i) = saveg_get(d, 1);
    d.psp_state(i, :) = saveg_get(d, 2);
    d.psp_tics(i, :) = saveg_get(d, 2);
    d.psp_sx(i, :) = saveg_get(d, 2);
    d.psp_sy(i, :) = saveg_get(d, 2);
    d.pl_didsecret(i) = saveg_get(d, 1);

    % will be set when unarc thinker
    d.pl_mo(i) = 0;
    d.pl_message{i} = '';
    d.pl_attacker(i) = 0;
end
end
