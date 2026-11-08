function A_BrainExplode(d, mo)
%A_BRAINEXPLODE  One more explosion from the dying boss brain.
E = d.E;
r1 = P_Random(d);
r2 = P_Random(d);
x = wrap32(d.mo_x(mo) + (r1 - r2) * 2048);
y = d.mo_y(mo);
z = 128 + P_Random(d) * 131072;     % 2*FRACUNIT
th = P_SpawnMobj(d, x, y, z, E.MT_ROCKET);
d.mo_momz(th) = P_Random(d) * 512;

P_SetMobjState(d, th, E.S_BRAINEXPLODE1);

d.mo_tics(th) = d.mo_tics(th) - bitand(P_Random(d), 7);
if d.mo_tics(th) < 1
    d.mo_tics(th) = 1;
end
end
