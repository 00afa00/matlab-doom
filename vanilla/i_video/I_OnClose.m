function I_OnClose(d)
%I_ONCLOSE  The window's close button: the game ends, and keeps its settings as Quit does.
d.quitting = true;
try
    M_SaveDefaults(d);
catch err
    fprintf('Settings not saved: %s\n', err.message);
end
I_ShutdownGraphics(d);
end
