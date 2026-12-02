function res = T_MovePlane(d, sector, speed, dest, crush, floorOrCeiling, direction)
%T_MOVEPLANE  Move a plane (floor or ceiling) and check for crushing. Returns a result_e number.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

switch floorOrCeiling
    case 0
        % FLOOR
        switch direction
            case -1
                % DOWN
                if wrap32(d.sec_floorheight(sector) - speed) < dest
                    lastpos = d.sec_floorheight(sector);
                    d.sec_floorheight(sector) = dest;
                    flag = P_ChangeSector(d, sector, crush);
                    if flag == true
                        d.sec_floorheight(sector) = lastpos;
                        P_ChangeSector(d, sector, crush);
                        % return crushed;
                    end
                    res = E.pastdest;
                    return;
                else
                    lastpos = d.sec_floorheight(sector);
                    d.sec_floorheight(sector) = wrap32(d.sec_floorheight(sector) - speed);
                    flag = P_ChangeSector(d, sector, crush);
                    if flag == true
                        d.sec_floorheight(sector) = lastpos;
                        P_ChangeSector(d, sector, crush);
                        res = E.crushed;
                        return;
                    end
                end

            case 1
                % UP
                if wrap32(d.sec_floorheight(sector) + speed) > dest
                    lastpos = d.sec_floorheight(sector);
                    d.sec_floorheight(sector) = dest;
                    flag = P_ChangeSector(d, sector, crush);
                    if flag == true
                        d.sec_floorheight(sector) = lastpos;
                        P_ChangeSector(d, sector, crush);
                        % return crushed;
                    end
                    res = E.pastdest;
                    return;
                else
                    % COULD GET CRUSHED
                    lastpos = d.sec_floorheight(sector);
                    d.sec_floorheight(sector) = wrap32(d.sec_floorheight(sector) + speed);
                    flag = P_ChangeSector(d, sector, crush);
                    if flag == true
                        if crush == true
                            res = E.crushed;
                            return;
                        end
                        d.sec_floorheight(sector) = lastpos;
                        P_ChangeSector(d, sector, crush);
                        res = E.crushed;
                        return;
                    end
                end
        end

    case 1
        % CEILING
        switch direction
            case -1
                % DOWN
                if wrap32(d.sec_ceilingheight(sector) - speed) < dest
                    lastpos = d.sec_ceilingheight(sector);
                    d.sec_ceilingheight(sector) = dest;
                    flag = P_ChangeSector(d, sector, crush);

                    if flag == true
                        d.sec_ceilingheight(sector) = lastpos;
                        P_ChangeSector(d, sector, crush);
                        % return crushed;
                    end
                    res = E.pastdest;
                    return;
                else
                    % COULD GET CRUSHED
                    lastpos = d.sec_ceilingheight(sector);
                    d.sec_ceilingheight(sector) = wrap32(d.sec_ceilingheight(sector) - speed);
                    flag = P_ChangeSector(d, sector, crush);

                    if flag == true
                        if crush == true
                            res = E.crushed;
                            return;
                        end
                        d.sec_ceilingheight(sector) = lastpos;
                        P_ChangeSector(d, sector, crush);
                        res = E.crushed;
                        return;
                    end
                end

            case 1
                % UP
                if wrap32(d.sec_ceilingheight(sector) + speed) > dest
                    lastpos = d.sec_ceilingheight(sector);
                    d.sec_ceilingheight(sector) = dest;
                    flag = P_ChangeSector(d, sector, crush);
                    if flag == true
                        d.sec_ceilingheight(sector) = lastpos;
                        P_ChangeSector(d, sector, crush);
                        % return crushed;
                    end
                    res = E.pastdest;
                    return;
                else
                    d.sec_ceilingheight(sector) = wrap32(d.sec_ceilingheight(sector) + speed);
                    P_ChangeSector(d, sector, crush);
                end
        end
end
res = E.ok;
end
