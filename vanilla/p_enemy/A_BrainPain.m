function A_BrainPain(d, mo) %#ok<INUSD>
%A_BRAINPAIN  The boss brain is hurt.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

S_StartSound(d, 0, d.E.sfx_bospn);
end
