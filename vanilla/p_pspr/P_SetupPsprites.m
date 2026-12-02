function P_SetupPsprites(d, p)
%P_SETUPPSPRITES  Called at start of level for each player.
% remove all psprites

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:2
    d.psp_state(p, i) = 0;
end

% spawn the gun
d.pl_pendingweapon(p) = d.pl_readyweapon(p);
P_BringUpWeapon(d, p);
end
