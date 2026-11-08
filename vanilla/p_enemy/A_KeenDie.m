function A_KeenDie(d, mo)
%A_KEENDIE  DOOM II special, map 32. Uses special tag 666.
A_Fall(d, mo);

% scan the remaining thinkers to see if all Keens are dead
th = d.th_next(1);
while th ~= 1
    if d.th_func(th) == d.E.TH_MOBJ
        mo2 = th;
        if mo2 ~= mo && d.mo_type(mo2) == d.mo_type(mo) && d.mo_health(mo2) > 0
            % other Keen not dead
            return;
        end
    end
    th = d.th_next(th);
end

% The negative of the tag stands in for C's local line_t. 3 is open in vldoor_e.
EV_DoDoor(d, -666, 3);
end
