function G_ExitLevel(d)
%G_EXITLEVEL  Leave the level by the normal exit.
d.secretexit = false;
d.gameaction = d.E.ga_completed;
end
