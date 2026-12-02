function P_RemoveMobj(d, mobj)
%P_REMOVEMOBJ  Take a mobj out of the world, queueing an item for respawn.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if bitand(d.mo_flags(mobj), E.MF_SPECIAL) && ~bitand(d.mo_flags(mobj), E.MF_DROPPED) ...
        && d.mo_type(mobj) ~= E.MT_INV && d.mo_type(mobj) ~= E.MT_INS
    h = d.iquehead + 1;
    d.itemrespawn_x(h) = d.mo_spawn_x(mobj);
    d.itemrespawn_y(h) = d.mo_spawn_y(mobj);
    d.itemrespawn_angle(h) = d.mo_spawn_angle(mobj);
    d.itemrespawn_type(h) = d.mo_spawn_type(mobj);
    d.itemrespawn_options(h) = d.mo_spawn_options(mobj);
    d.itemrespawntime(h) = d.leveltime;
    d.iquehead = bitand(d.iquehead + 1, 127);      % ITEMQUESIZE - 1

    % lose one off the end?
    if d.iquehead == d.iquetail
        d.iquetail = bitand(d.iquetail + 1, 127);
    end
end

% unlink from sector and block lists
P_UnsetThingPosition(d, mobj);

% stop any playing sound
S_StopSound(d, mobj);

% free block
P_RemoveThinker(d, mobj);
end
