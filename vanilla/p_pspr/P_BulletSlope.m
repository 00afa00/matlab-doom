function P_BulletSlope(d, mo)
%P_BULLETSLOPE  Sets a slope so a near miss is at aproximately the height of the intended target.
% see which target is to be aimed at
an = d.mo_angle(mo);
d.bulletslope = P_AimLineAttack(d, mo, an, 16 * 64 * 65536);

if ~d.linetarget
    an = mod(an + 67108864, 4294967296);    % 1 << 26
    d.bulletslope = P_AimLineAttack(d, mo, an, 16 * 64 * 65536);
    if ~d.linetarget
        an = mod(an - 134217728, 4294967296);    % 2 << 26
        d.bulletslope = P_AimLineAttack(d, mo, an, 16 * 64 * 65536);
    end
end
end
