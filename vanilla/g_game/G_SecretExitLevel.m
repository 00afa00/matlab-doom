function G_SecretExitLevel(d)
%G_SECRETEXITLEVEL  Leave the level by the secret exit, if Doom 2 has the secret levels.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if strcmp(d.gamemode, 'commercial') && W_CheckNumForName(d, 'MAP31') < 0
    d.secretexit = false;
else
    d.secretexit = true;
end
d.gameaction = d.E.ga_completed;
end
