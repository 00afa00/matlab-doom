function T_Glow(d, id)
%T_GLOW  One tic of a glowing light.
g = d.th_data{id};
switch g.direction
    case -1
        % DOWN
        d.sec_lightlevel(g.sector) = d.sec_lightlevel(g.sector) - d.E.GLOWSPEED;
        if d.sec_lightlevel(g.sector) <= g.minlight
            d.sec_lightlevel(g.sector) = d.sec_lightlevel(g.sector) + d.E.GLOWSPEED;
            g.direction = 1;
        end

    case 1
        % UP
        d.sec_lightlevel(g.sector) = d.sec_lightlevel(g.sector) + d.E.GLOWSPEED;
        if d.sec_lightlevel(g.sector) >= g.maxlight
            d.sec_lightlevel(g.sector) = d.sec_lightlevel(g.sector) - d.E.GLOWSPEED;
            g.direction = -1;
        end
end
d.th_data{id} = g;
end
