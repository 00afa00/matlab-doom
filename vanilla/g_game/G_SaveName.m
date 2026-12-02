function name = G_SaveName(d, slot)
%G_SAVENAME  The file of a save slot, in the saves folder. C writes to the current folder.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if M_CheckParm(d, '-cdrom')
    name = sprintf('c:\\doomdata\\doomsav%d.dsg', slot);
else
    name = fullfile(d.savedir, sprintf('doomsav%d.dsg', slot));
end
end
