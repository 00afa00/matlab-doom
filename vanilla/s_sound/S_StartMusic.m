function S_StartMusic(d, m_id)
%S_STARTMUSIC  Starts some music with the music id found in sounds.h.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

S_ChangeMusic(d, m_id, false);
end
