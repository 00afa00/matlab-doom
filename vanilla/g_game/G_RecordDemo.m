function G_RecordDemo(d, name)
%G_RECORDDEMO  Get ready to record a demo. It goes to the saves folder.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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
