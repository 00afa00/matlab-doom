function G_SecretExitLevel(d)
%G_SECRETEXITLEVEL  Leave the level by the secret exit, if Doom 2 has the secret levels.
if strcmp(d.gamemode, 'commercial') && W_CheckNumForName(d, 'MAP31') < 0
    d.secretexit = false;
else
    d.secretexit = true;
end
d.gameaction = d.E.ga_completed;
end
