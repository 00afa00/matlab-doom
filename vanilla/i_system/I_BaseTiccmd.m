function cmd = I_BaseTiccmd(~)
%I_BASETICCMD  The ticcmd that G_BuildTiccmd starts from: all zero, as in C.
cmd = struct('forwardmove', 0, 'sidemove', 0, 'angleturn', 0, 'consistancy', 0, 'chatchar', 0, 'buttons', 0);
end
