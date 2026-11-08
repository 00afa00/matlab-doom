function I_ReleaseMouse(d)
%I_RELEASEMOUSE  Shows the pointer again and stops following the mouse.
if d.i_buttons ~= 0
    % The button's release will not be seen by the game any more.
    d.i_buttons = 0;
    I_QueueEvent(d, d.E.ev_mouse, 0, 0, 0);
end
if ~d.i_grabbed, return; end
d.i_grabbed = false;
if ~isempty(d.i_fig) && isvalid(d.i_fig)
    set(d.i_fig, 'Pointer', 'arrow');
end
end
