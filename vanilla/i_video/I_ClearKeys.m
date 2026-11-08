function I_ClearKeys(d)
%I_CLEARKEYS  Lets go of every key the game thinks is held. The window does not see a key
%   released after it has lost the focus, and the player would otherwise keep walking.
for key = find(d.i_keydown)
    d.i_keydown(key) = false;
    I_QueueEvent(d, d.E.ev_keyup, key, 0, 0);
end
d.i_alttimer = [];
end
