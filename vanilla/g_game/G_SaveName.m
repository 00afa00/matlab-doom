function name = G_SaveName(d, slot)
%G_SAVENAME  The file of a save slot, in the saves folder. C writes to the current folder.
if M_CheckParm(d, '-cdrom')
    name = sprintf('c:\\doomdata\\doomsav%d.dsg', slot);
else
    name = fullfile(d.savedir, sprintf('doomsav%d.dsg', slot));
end
end
