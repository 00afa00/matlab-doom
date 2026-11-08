function wipe_EndScreen(d, x, y, width, height) %#ok<INUSD>
%WIPE_ENDSCREEN  Keep the new screen, and restore the old. wipe_scr_end is screens[3].
d.scr3 = d.scr0;
d.scr0 = d.scr2;                            % restore start scr.
end
