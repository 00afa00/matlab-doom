function I_ShutdownMusic(d)
%I_SHUTDOWNMUSIC  Closes the sequencer and synthesizer. Safe to call at any time, and more than once.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.mus_on = false;
d.mus_sequence = [];
sequencer = d.mus_sequencer;
synth = d.mus_synth;
d.mus_sequencer = [];
d.mus_synth = [];
try
    if ~isempty(sequencer)
        sequencer.stop();
        sequencer.close();
    end
catch
    % Go on to close the synthesizer.
end
try
    if ~isempty(synth), synth.close(); end
catch
    % Nothing more can be done.
end
end
