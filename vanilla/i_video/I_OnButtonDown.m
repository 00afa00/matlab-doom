function I_OnButtonDown(d)
%I_ONBUTTONDOWN  A click: the first takes hold of the mouse, later ones are its buttons.
if ~d.i_grabbed
    % Coming back to the window: keys let go of while away were never seen.
    I_ClearKeys(d);
    I_GrabMouse(d);
    return;
end
% C's data1: bit 0 the left button, 1 the middle, 2 the right. MATLAB reports the left button with
% Shift as 'extend' and with Ctrl as 'alt', and those keys are Doom's run and fire keys.
switch get(d.i_fig, 'SelectionType')
    case 'extend'
        bit = 2;
        if d.i_keydown(d.E.KEY_RSHIFT), bit = 1; end
    case 'alt'
        bit = 4;
        if d.i_keydown(d.E.KEY_RCTRL), bit = 1; end
    case 'open'
        bit = d.i_lastbutton;               % the second press of a double click
    otherwise
        bit = 1;
end
d.i_lastbutton = bit;
d.i_buttons = bitor(d.i_buttons, bit);
I_QueueEvent(d, d.E.ev_mouse, d.i_buttons, 0, 0);
end
