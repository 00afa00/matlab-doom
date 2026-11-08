function A_Punch(d, p, psp) %#ok<INUSD>
%A_PUNCH  Fist attack.
E = d.E;
mo = d.pl_mo(p);

damage = (rem(P_Random(d), 10) + 1) * 2;

if d.pl_powers(p, E.pw_strength + 1)
    damage = damage * 10;
end

angle = d.mo_angle(mo);
r1 = P_Random(d);
r2 = P_Random(d);
angle = mod(angle + (r1 - r2) * 262144, 4294967296);
slope = P_AimLineAttack(d, mo, angle, E.MELEERANGE);
P_LineAttack(d, mo, angle, E.MELEERANGE, slope, damage);

% turn to face target
if d.linetarget > 0
    S_StartSound(d, mo, E.sfx_punch);
    d.mo_angle(mo) = R_PointToAngle2(d, d.mo_x(mo), d.mo_y(mo), ...
        d.mo_x(d.linetarget), d.mo_y(d.linetarget));
end
end
