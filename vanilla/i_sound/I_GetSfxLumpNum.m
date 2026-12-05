function lump = I_GetSfxLumpNum(d, sfx)
%I_GETSFXLUMPNUM  The lump of a sound, DSPISTOL if the WAD has none. 0 in a test, as the reference.
%   Doom II's sounds are asked for by name even with shareware. C's getsfx has the same fallback.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.fakeclock && ~d.snd_capture
    lump = 0;
    return;
end
lump = W_CheckNumForName(d, ['ds' d.sfx_name{sfx + 1}]);
if lump == -1
    lump = W_GetNumForName(d, 'dspistol');
end
end
