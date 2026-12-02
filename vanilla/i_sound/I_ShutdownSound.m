function I_ShutdownSound(d)
%I_SHUTDOWNSOUND  Closes the sound output. Safe to call at any time, and more than once.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.snd_on = false;
d.mix_active(:) = false;
line = d.snd_line;
d.snd_line = [];
if isempty(line), return; end
try
    line.stop();
    line.close();
catch
    % Nothing more can be done with a line that will not close.
end
end
