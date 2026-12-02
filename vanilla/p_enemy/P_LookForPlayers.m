function r = P_LookForPlayers(d, actor, allaround)
%P_LOOKFORPLAYERS  True if a player is targeted. If allaround is false, only look 180
%   degrees in front. As in C, the count stops the search after two players.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

c = 0;
stop = mod(d.mo_lastlook(actor) - 1, 4);

while true
    % Every continue of C's for loop ends in this step, at the bottom of each branch below.
    if ~d.playeringame(d.mo_lastlook(actor) + 1)
        d.mo_lastlook(actor) = bitand(d.mo_lastlook(actor) + 1, 3);
        continue;
    end

    done = c == 2;
    c = c + 1;
    if done || d.mo_lastlook(actor) == stop
        % done looking
        r = false;
        return;
    end

    player = d.mo_lastlook(actor) + 1;

    if d.pl_health(player) <= 0
        d.mo_lastlook(actor) = bitand(d.mo_lastlook(actor) + 1, 3);
        continue;       % dead
    end

    if ~P_CheckSight(d, actor, d.pl_mo(player))
        d.mo_lastlook(actor) = bitand(d.mo_lastlook(actor) + 1, 3);
        continue;       % out of sight
    end

    if ~allaround
        plmo = d.pl_mo(player);
        an = mod(R_PointToAngle2(d, d.mo_x(actor), d.mo_y(actor), d.mo_x(plmo), d.mo_y(plmo)) ...
            - d.mo_angle(actor), 4294967296);

        if an > E.ANG90 && an < E.ANG270
            dist = P_AproxDistance(wrap32(d.mo_x(plmo) - d.mo_x(actor)), ...
                wrap32(d.mo_y(plmo) - d.mo_y(actor)));
            % if real close, react anyway
            if dist > E.MELEERANGE
                d.mo_lastlook(actor) = bitand(d.mo_lastlook(actor) + 1, 3);
                continue;   % behind back
            end
        end
    end

    d.mo_target(actor) = d.pl_mo(player);
    r = true;
    return;
end
end
