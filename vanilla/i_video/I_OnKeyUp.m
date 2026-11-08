function I_OnKeyUp(d, ev)
%I_ONKEYUP  A key release in the window.
key = xlatekey(d, ev);
if key == 0, return; end
if key == d.E.KEY_RALT, d.i_alttimer = []; end
d.i_keydown(key) = false;
I_QueueEvent(d, d.E.ev_keyup, key, 0, 0);
end
