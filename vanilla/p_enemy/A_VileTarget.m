function A_VileTarget(d, actor)
%A_VILETARGET  Spawn the hellfire.
if d.mo_target(actor) == 0
    return;
end

A_FaceTarget(d, actor);

% The target's x is given twice. This is what C does.
target = d.mo_target(actor);
fog = P_SpawnMobj(d, d.mo_x(target), d.mo_x(target), d.mo_z(target), d.E.MT_FIRE);

d.mo_tracer(actor) = fog;
d.mo_target(fog) = actor;
d.mo_tracer(fog) = d.mo_target(actor);
A_Fire(d, fog);
end
