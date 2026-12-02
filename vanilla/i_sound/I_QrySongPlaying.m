function playing = I_QrySongPlaying(d, ~)
%I_QRYSONGPLAYING  Whether the song is playing. Always false with no music device.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

playing = false;
if ~d.mus_on, return; end
try
    playing = d.mus_sequencer.isRunning();
catch
    d.mus_on = false;                       % a lost device must not stop the game
end
end
