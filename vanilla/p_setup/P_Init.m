function P_Init(d)
%P_INIT  Switches and animations, once at startup. Sprites come with the renderer.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

P_InitSwitchList(d);
P_InitPicAnims(d);
end
