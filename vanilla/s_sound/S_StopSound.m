function S_StopSound(d, origin)
%S_STOPSOUND  Stops the first channel with this origin. An origin of 0 matches sounds with none.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for cnum = 1:d.numChannels
    if d.ch_sfx(cnum) && d.ch_origin(cnum) == origin
        S_StopChannel(d, cnum);
        break;
    end
end
end
