function T_MoveFloor(d, id)
%T_MOVEFLOOR  Move a floor to its destination, up or down.
E = d.E;
floor = d.th_data{id};

res = T_MovePlane(d, floor.sector, floor.speed, floor.floordestheight, floor.crush, 0, floor.direction);

if bitand(d.leveltime, 7) == 0
    S_StartSector(d, floor.sector, E.sfx_stnmov);
end

if res == E.pastdest
    d.sec_specialdata(floor.sector) = 0;

    if floor.direction == 1
        switch floor.type
            case E.donutRaise
                d.sec_special(floor.sector) = floor.newspecial;
                d.sec_floorpic(floor.sector) = floor.texture;
        end
    elseif floor.direction == -1
        switch floor.type
            case E.lowerAndChange
                d.sec_special(floor.sector) = floor.newspecial;
                d.sec_floorpic(floor.sector) = floor.texture;
        end
    end
    P_RemoveThinker(d, id);

    S_StartSector(d, floor.sector, E.sfx_pstop);
end
end
