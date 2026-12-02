function M_QuickSaveResponse(d, ch)
%M_QUICKSAVERESPONSE  The answer to the quicksave question.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ch == double('y')
    M_DoSave(d, d.quickSaveSlot);
    S_StartSound(d, 0, d.E.sfx_swtchx);
end
end
