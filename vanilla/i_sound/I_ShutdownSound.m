function I_ShutdownSound(d)
%I_SHUTDOWNSOUND  Closes the sound output. Safe to call at any time, and more than once.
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
