function D_DoomLoop(d)
%D_DOOMLOOP  Run frames until I_Quit, or the end of a timed demo.
if d.demorecording
    G_BeginRecording(d);
end
I_InitGraphics(d);
while ~d.quitting
    D_RunFrame(d);
end
end
