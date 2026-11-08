function A_SkullAttack(d, actor)
%A_SKULLATTACK  Fly at the player like a missile.
SKULLSPEED = 1310720;       % 20*FRACUNIT

if d.mo_target(actor) == 0
    return;
end

dest = d.mo_target(actor);
d.mo_flags(actor) = bitor(d.mo_flags(actor), d.E.MF_SKULLFLY);

S_StartSound(d, actor, d.mi_attacksound(d.mo_type(actor) + 1));
A_FaceTarget(d, actor);
an = floor(d.mo_angle(actor) / 524288);
d.mo_momx(actor) = FixedMul(SKULLSPEED, d.finecosine(an + 1));
d.mo_momy(actor) = FixedMul(SKULLSPEED, d.finesine(an + 1));
dist = P_AproxDistance(wrap32(d.mo_x(dest) - d.mo_x(actor)), wrap32(d.mo_y(dest) - d.mo_y(actor)));
dist = fix(dist / SKULLSPEED);

if dist < 1
    dist = 1;
end
d.mo_momz(actor) = fix(wrap32(d.mo_z(dest) + floor(d.mo_height(dest) / 2) - d.mo_z(actor)) / dist);
end
