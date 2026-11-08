function I_Quit(d)
%I_QUIT  Shuts down as C does, and sets d.quitting. MATLAB stays open: D_DoomLoop ends at this.
d.quitting = true;
if exist('D_QuitNetGame', 'file'), D_QuitNetGame(d); end
I_ShutdownSound(d);
I_ShutdownMusic(d);
if exist('M_SaveDefaults', 'file'), M_SaveDefaults(d); end
I_ShutdownGraphics(d);
end
