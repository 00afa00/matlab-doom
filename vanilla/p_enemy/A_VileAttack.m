function A_VileAttack(d, actor)
%A_VILEATTACK  An arch-vile's flames hurt the target and throw it up.
E = d.E;
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);

if ~P_CheckSight(d, actor, d.mo_target(actor))
    return;
end

S_StartSound(d, actor, E.sfx_barexp);
P_DamageMobj(d, d.mo_target(actor), actor, actor, 20);
% 1000*FRACUNIT/mass
d.mo_momz(d.mo_target(actor)) = fix(65536000 / d.mi_mass(d.mo_type(d.mo_target(actor)) + 1));

an = floor(d.mo_angle(actor) / 524288);

fire = d.mo_tracer(actor);

if fire == 0
    return;
end

% move the fire between the vile and the player
d.mo_x(fire) = wrap32(d.mo_x(d.mo_target(actor)) - FixedMul(1572864, d.finecosine(an + 1)));
d.mo_y(fire) = wrap32(d.mo_y(d.mo_target(actor)) - FixedMul(1572864, d.finesine(an + 1)));
P_RadiusAttack(d, fire, actor, 70);
end
