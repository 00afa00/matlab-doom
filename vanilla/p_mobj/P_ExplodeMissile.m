function P_ExplodeMissile(d, mo)
%P_EXPLODEMISSILE  Stop a missile and put it in its death state.
E = d.E;
d.mo_momx(mo) = 0;
d.mo_momy(mo) = 0;
d.mo_momz(mo) = 0;

P_SetMobjState(d, mo, d.mi_deathstate(d.mo_type(mo) + 1));

d.mo_tics(mo) = d.mo_tics(mo) - bitand(P_Random(d), 3);

if d.mo_tics(mo) < 1
    d.mo_tics(mo) = 1;
end

d.mo_flags(mo) = d.mo_flags(mo) - bitand(d.mo_flags(mo), E.MF_MISSILE);

if d.mi_deathsound(d.mo_type(mo) + 1)
    S_StartSound(d, mo, d.mi_deathsound(d.mo_type(mo) + 1));
end
end
