function A_CloseShotgun2(d, p, psp)
%A_CLOSESHOTGUN2  The super shotgun closes, and may fire again.
S_StartSound(d, d.pl_mo(p), d.E.sfx_dbcls);
A_ReFire(d, p, psp);
end
