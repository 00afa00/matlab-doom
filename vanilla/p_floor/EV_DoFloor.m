function rtn = EV_DoFloor(d, line, floortype)
%EV_DOFLOOR  Handle floor types. LINE may be negative: see P_FindSectorFromLineTag. Only
%   raiseFloor24AndChange reads the line otherwise, and no caller without a line uses it.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

secnum = -1;
rtn = 0;
while true
    secnum = P_FindSectorFromLineTag(d, line, secnum);
    if secnum < 0
        break;
    end
    sec = secnum + 1;

    % ALREADY MOVING?  IF SO, KEEP GOING...
    if d.sec_specialdata(sec) ~= 0
        continue;
    end

    % new floor thinker
    rtn = 1;
    id = d.newThinker();
    P_AddThinker(d, id, E.TH_FLOOR);
    d.sec_specialdata(sec) = id;
    % texture and newspecial are only set for some types in C, and otherwise hold
    % whatever was in memory.
    floor = struct('type', floortype, 'crush', false, 'sector', 0, 'direction', 0, ...
        'newspecial', 0, 'texture', 0, 'floordestheight', 0, 'speed', 0);

    switch floortype
        case E.lowerFloor
            floor.direction = -1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED;
            floor.floordestheight = P_FindHighestFloorSurrounding(d, sec);

        case E.lowerFloorToLowest
            floor.direction = -1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED;
            floor.floordestheight = P_FindLowestFloorSurrounding(d, sec);

        case E.turboLower
            floor.direction = -1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED * 4;
            floor.floordestheight = P_FindHighestFloorSurrounding(d, sec);
            if floor.floordestheight ~= d.sec_floorheight(sec)
                floor.floordestheight = wrap32(floor.floordestheight + 8 * 65536);
            end

        case {E.raiseFloorCrush, E.raiseFloor}
            if floortype == E.raiseFloorCrush
                floor.crush = true;
            end
            floor.direction = 1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED;
            floor.floordestheight = P_FindLowestCeilingSurrounding(d, sec);
            if floor.floordestheight > d.sec_ceilingheight(sec)
                floor.floordestheight = d.sec_ceilingheight(sec);
            end
            floor.floordestheight = wrap32(floor.floordestheight - ...
                (8 * 65536) * (floortype == E.raiseFloorCrush));

        case E.raiseFloorTurbo
            floor.direction = 1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED * 4;
            floor.floordestheight = P_FindNextHighestFloor(d, sec, d.sec_floorheight(sec));

        case E.raiseFloorToNearest
            floor.direction = 1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED;
            floor.floordestheight = P_FindNextHighestFloor(d, sec, d.sec_floorheight(sec));

        case E.raiseFloor24
            floor.direction = 1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED;
            floor.floordestheight = wrap32(d.sec_floorheight(floor.sector) + 24 * 65536);

        case E.raiseFloor512
            floor.direction = 1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED;
            floor.floordestheight = wrap32(d.sec_floorheight(floor.sector) + 512 * 65536);

        case E.raiseFloor24AndChange
            floor.direction = 1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED;
            floor.floordestheight = wrap32(d.sec_floorheight(floor.sector) + 24 * 65536);
            d.sec_floorpic(sec) = d.sec_floorpic(d.ln_frontsector(line));
            d.sec_special(sec) = d.sec_special(d.ln_frontsector(line));

        case E.raiseToTexture
            minsize = E.MAXINT;

            floor.direction = 1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED;
            for i = 0:d.sec_linecount(sec) - 1
                if twoSided(d, secnum + 1, i)
                    side = getSide(d, secnum + 1, i, 0);
                    if d.sd_bottomtexture(side) >= 0
                        if d.textureheight(d.sd_bottomtexture(side) + 1) < minsize
                            minsize = d.textureheight(d.sd_bottomtexture(side) + 1);
                        end
                    end
                    side = getSide(d, secnum + 1, i, 1);
                    if d.sd_bottomtexture(side) >= 0
                        if d.textureheight(d.sd_bottomtexture(side) + 1) < minsize
                            minsize = d.textureheight(d.sd_bottomtexture(side) + 1);
                        end
                    end
                end
            end
            floor.floordestheight = wrap32(d.sec_floorheight(floor.sector) + minsize);

        case E.lowerAndChange
            floor.direction = -1;
            floor.sector = sec;
            floor.speed = E.FLOORSPEED;
            floor.floordestheight = P_FindLowestFloorSurrounding(d, sec);
            floor.texture = d.sec_floorpic(sec);

            % As in C, sec changes inside this loop, and so does the loop's limit.
            i = 0;
            while i < d.sec_linecount(sec)
                if twoSided(d, secnum + 1, i)
                    if d.sd_sector(getSide(d, secnum + 1, i, 0)) == secnum + 1
                        sec = getSector(d, secnum + 1, i, 1);

                        if d.sec_floorheight(sec) == floor.floordestheight
                            floor.texture = d.sec_floorpic(sec);
                            floor.newspecial = d.sec_special(sec);
                            break;
                        end
                    else
                        sec = getSector(d, secnum + 1, i, 0);

                        if d.sec_floorheight(sec) == floor.floordestheight
                            floor.texture = d.sec_floorpic(sec);
                            floor.newspecial = d.sec_special(sec);
                            break;
                        end
                    end
                end
                i = i + 1;
            end
    end
    d.th_data{id} = floor;
end
end
