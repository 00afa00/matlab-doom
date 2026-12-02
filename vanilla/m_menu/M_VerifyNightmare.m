function M_VerifyNightmare(d, ch)
%M_VERIFYNIGHTMARE  The answer to the nightmare question.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ch ~= double('y')
    return;
end
G_DeferedInitNew(d, 4, d.epi + 1, 1);       % nightmare
M_ClearMenus(d);
end
