function I_OnButtonUp(d)
%I_ONBUTTONUP  A button let go. MATLAB does not say which, so with two held both are let go.
if d.i_buttons == 0, return; end
d.i_buttons = 0;
I_QueueEvent(d, d.E.ev_mouse, 0, 0, 0);
end
