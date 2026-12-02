function G_PlayerReborn(d, p)
%G_PLAYERREBORN  After a death almost everything is cleared. Frags and counts stay.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
d.pl_mo(p) = 0;
d.pl_playerstate(p) = E.PST_LIVE;
d.pl_viewz(p) = 0;
d.pl_viewheight(p) = 0;
d.pl_deltaviewheight(p) = 0;
d.pl_bob(p) = 0;
d.pl_health(p) = E.MAXHEALTH;
d.pl_armorpoints(p) = 0;
d.pl_armortype(p) = 0;
d.pl_powers(p, :) = 0;
d.pl_cards(p, :) = 0;
d.pl_backpack(p) = 0;
d.pl_readyweapon(p) = E.wp_pistol;
d.pl_pendingweapon(p) = E.wp_pistol;
d.pl_weaponowned(p, :) = 0;
d.pl_weaponowned(p, E.wp_fist + 1) = 1;
d.pl_weaponowned(p, E.wp_pistol + 1) = 1;
d.pl_ammo(p, :) = 0;
d.pl_ammo(p, E.am_clip + 1) = 50;
d.pl_maxammo(p, :) = d.maxammo_table;
d.pl_attackdown(p) = 1;                     % do not do anything immediately
d.pl_usedown(p) = 1;
d.pl_cheats(p) = 0;
d.pl_refire(p) = 0;
d.pl_message{p} = '';
d.pl_damagecount(p) = 0;
d.pl_bonuscount(p) = 0;
d.pl_attacker(p) = 0;
d.pl_extralight(p) = 0;
d.pl_fixedcolormap(p) = 0;
d.pl_colormap(p) = 0;
d.pl_didsecret(p) = 0;
d.psp_state(p, :) = 0;
d.psp_tics(p, :) = 0;
d.psp_sx(p, :) = 0;
d.psp_sy(p, :) = 0;
d.cmd_forwardmove(p) = 0;
d.cmd_sidemove(p) = 0;
d.cmd_angleturn(p) = 0;
d.cmd_buttons(p) = 0;
d.cmd_chatchar(p) = 0;
end
