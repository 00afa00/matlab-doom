function I_ShutdownGraphics(d)
%I_SHUTDOWNGRAPHICS  Gives the mouse back and closes the window. Safe to call more than once.
I_ReleaseMouse(d);
fig = d.i_fig;
d.i_fig = [];
d.i_im = [];
if ~isempty(fig) && isvalid(fig), delete(fig); end
end
