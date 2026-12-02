function A_PainShootSkull(d, actor, angle)
%A_PAINSHOOTSKULL  Spawn a lost soul and launch it at the target.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% count total number of skull currently on the level
count = 0;

currentthinker = d.th_next(1);
while currentthinker ~= 1
    if d.th_func(currentthinker) == E.TH_MOBJ && d.mo_type(currentthinker) == E.MT_SKULL
        count = count + 1;
    end
    currentthinker = d.th_next(currentthinker);
end

% if there are allready 20 skulls on the level, don't spit another one
if count > 20
    return;
end

% okay, there's playe for another one
an = floor(angle / 524288);

% 4*FRACUNIT + 3*(radius + radius)/2
prestep = 262144 + fix(3 * (d.mi_radius(d.mo_type(actor) + 1) + d.mi_radius(E.MT_SKULL + 1)) / 2);

x = wrap32(d.mo_x(actor) + FixedMul(prestep, d.finecosine(an + 1)));
y = wrap32(d.mo_y(actor) + FixedMul(prestep, d.finesine(an + 1)));
z = wrap32(d.mo_z(actor) + 524288);     % 8*FRACUNIT

newmobj = P_SpawnMobj(d, x, y, z, E.MT_SKULL);

% Check for movements.
if ~P_TryMove(d, newmobj, d.mo_x(newmobj), d.mo_y(newmobj))
    % kill it immediately
    P_DamageMobj(d, newmobj, actor, actor, 10000);
    return;
end

d.mo_target(newmobj) = d.mo_target(actor);
A_SkullAttack(d, newmobj);
end
