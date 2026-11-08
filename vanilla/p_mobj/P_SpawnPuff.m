function P_SpawnPuff(d, x, y, z)
%P_SPAWNPUFF  A puff of smoke where a shot hit.
E = d.E;
r1 = P_Random(d);
r2 = P_Random(d);
z = wrap32(z + (r1 - r2) * 1024);

th = P_SpawnMobj(d, x, y, z, E.MT_PUFF);
d.mo_momz(th) = 65536;
d.mo_tics(th) = d.mo_tics(th) - bitand(P_Random(d), 3);

if d.mo_tics(th) < 1
    d.mo_tics(th) = 1;
end

% don't make punches spark on the wall
if d.attackrange == E.MELEERANGE
    P_SetMobjState(d, th, E.S_PUFF3);
end
end
