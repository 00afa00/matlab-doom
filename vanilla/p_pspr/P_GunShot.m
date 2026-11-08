function P_GunShot(d, mo, accurate)
%P_GUNSHOT  One bullet, along d.bulletslope.
damage = 5 * (rem(P_Random(d), 3) + 1);
angle = d.mo_angle(mo);

if ~accurate
    r1 = P_Random(d);
    r2 = P_Random(d);
    angle = mod(angle + (r1 - r2) * 262144, 4294967296);
end

P_LineAttack(d, mo, angle, d.E.MISSILERANGE, d.bulletslope, damage);
end
