function G_RecordDemo(d, name)
%G_RECORDDEMO  Get ready to record a demo. It goes to the saves folder.
d.usergame = false;
d.demoname = [name '.lmp'];
maxsize = 131072;                           % 0x20000
i = M_CheckParm(d, '-maxdemo');
if i && i < d.myargc - 1
    maxsize = fix(str2double(d.myargv{i + 2})) * 1024;
end
d.demodata = zeros(maxsize, 1, 'uint8');
d.demoend = maxsize;
d.demorecording = true;
end
