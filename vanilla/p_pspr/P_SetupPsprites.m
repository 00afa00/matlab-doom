function P_SetupPsprites(d, p)
%P_SETUPPSPRITES  Called at start of level for each player.
% remove all psprites
for i = 1:2
    d.psp_state(p, i) = 0;
end

% spawn the gun
d.pl_pendingweapon(p) = d.pl_readyweapon(p);
P_BringUpWeapon(d, p);
end
