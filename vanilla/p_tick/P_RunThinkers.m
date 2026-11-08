function P_RunThinkers(d)
%P_RUNTHINKERS  Every thinker takes its turn, in list order.
t = d.th_next(1);
while t ~= 1
    f = d.th_func(t);
    if f == 1
        P_MobjThinker(d, t);
    elseif f == -1
        % Time to remove it.
        d.th_prev(d.th_next(t)) = d.th_prev(t);
        d.th_next(d.th_prev(t)) = d.th_next(t);
    elseif f ~= 0
        switch f
            case 2
                T_VerticalDoor(d, t);
            case 3
                T_MoveFloor(d, t);
            case 4
                T_MoveCeiling(d, t);
            case 5
                T_PlatRaise(d, t);
            case 6
                T_LightFlash(d, t);
            case 7
                T_StrobeFlash(d, t);
            case 8
                T_Glow(d, t);
            case 9
                T_FireFlicker(d, t);
        end
    end
    t = d.th_next(t);
end
end
