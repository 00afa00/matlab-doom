function A_Raise(d, p, psp)
%A_RAISE  Raises the weapon, and changes to the ready state at the top.
d.psp_sy(p, psp) = d.psp_sy(p, psp) - 6 * 65536;    % RAISESPEED

if d.psp_sy(p, psp) > 32 * 65536    % WEAPONTOP
    return;
end

d.psp_sy(p, psp) = 32 * 65536;

% The weapon has been raised all the way,
%  so change to the ready state.
newstate = d.wi_readystate(d.pl_readyweapon(p) + 1);

P_SetPsprite(d, p, 1, newstate);
end
