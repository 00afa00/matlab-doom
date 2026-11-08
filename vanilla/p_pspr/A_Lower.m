function A_Lower(d, p, psp)
%A_LOWER  Lowers current weapon, and changes weapon at bottom.
d.psp_sy(p, psp) = d.psp_sy(p, psp) + 6 * 65536;    % LOWERSPEED

% Is already down.
if d.psp_sy(p, psp) < 128 * 65536    % WEAPONBOTTOM
    return;
end

% Player is dead.
if d.pl_playerstate(p) == d.E.PST_DEAD
    d.psp_sy(p, psp) = 128 * 65536;

    % don't bring weapon back up
    return;
end

% The old weapon has been lowered off the screen,
% so change the weapon and start raising it
if ~d.pl_health(p)
    % Player is dead, so keep the weapon off screen.
    P_SetPsprite(d, p, 1, d.E.S_NULL);
    return;
end

d.pl_readyweapon(p) = d.pl_pendingweapon(p);

P_BringUpWeapon(d, p);
end
