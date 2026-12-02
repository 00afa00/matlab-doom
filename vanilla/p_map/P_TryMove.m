function r = P_TryMove(d, thing, x, y)
%P_TRYMOVE  Attempts to move to a new position, crossing special lines unless MF_TELEPORT is set.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
d.floatok = false;
if ~P_CheckPosition(d, thing, x, y)
    r = false;  % solid wall or thing
    return;
end

if bitand(d.mo_flags(thing), E.MF_NOCLIP) == 0
    if wrap32(d.tmceilingz - d.tmfloorz) < d.mo_height(thing)
        r = false;  % doesn't fit
        return;
    end
    d.floatok = true;
    if bitand(d.mo_flags(thing), E.MF_TELEPORT) == 0 ...
            && wrap32(d.tmceilingz - d.mo_z(thing)) < d.mo_height(thing)
        r = false;  % mobj must lower itself to fit
        return;
    end
    if bitand(d.mo_flags(thing), E.MF_TELEPORT) == 0 ...
            && wrap32(d.tmfloorz - d.mo_z(thing)) > 1572864
        r = false;  % too big a step up
        return;
    end
    if bitand(d.mo_flags(thing), bitor(E.MF_DROPOFF, E.MF_FLOAT)) == 0 ...
            && wrap32(d.tmfloorz - d.tmdropoffz) > 1572864
        r = false;  % don't stand over a dropoff
        return;
    end
end

% the move is ok, so link the thing into its new position
P_UnsetThingPosition(d, thing);

oldx = d.mo_x(thing);
oldy = d.mo_y(thing);
d.mo_floorz(thing) = d.tmfloorz;
d.mo_ceilingz(thing) = d.tmceilingz;
d.mo_x(thing) = x;
d.mo_y(thing) = y;

P_SetThingPosition(d, thing);

% if any special lines were hit, do the effect
if bitand(d.mo_flags(thing), bitor(E.MF_TELEPORT, E.MF_NOCLIP)) == 0
    % while (numspechit--): the global is read each time, because the line specials can
    % change it, and it ends as -1.
    while true
        n = d.numspechit;
        d.numspechit = n - 1;
        if n == 0
            break;
        end
        % see if the line was crossed
        ld = d.spechit(d.numspechit + 1);
        side = P_PointOnLineSide(d, d.mo_x(thing), d.mo_y(thing), ld);
        oldside = P_PointOnLineSide(d, oldx, oldy, ld);
        if side ~= oldside
            if d.ln_special(ld) ~= 0
                P_CrossSpecialLine(d, ld, oldside, thing);
            end
        end
    end
end

r = true;
end
