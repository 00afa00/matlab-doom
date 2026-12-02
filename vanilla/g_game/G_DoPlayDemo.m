function G_DoPlayDemo(d, name)
%G_DOPLAYDEMO  Start playing a demo from a lump. The name is d.defdemoname unless given.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if nargin >= 2, d.defdemoname = name; end
d.gameaction = d.E.ga_nothing;
b = W_CacheLumpNum(d, W_GetNumForName(d, d.defdemoname));
d.demodata = b;
% C's source says VERSION here. The reference is built with this test, for 1.9 demos.
if b(1) < 106
    fprintf(2, 'Demo is from a different game version!\n');
    d.gameaction = d.E.ga_nothing;
    return;
end
skill = double(b(2));
episode = double(b(3));
map = double(b(4));
d.deathmatch = double(b(5));
d.respawnparm = b(6) ~= 0;
d.fastparm = b(7) ~= 0;
d.nomonsters = b(8) ~= 0;
d.consoleplayer = double(b(9)) + 1;
d.playeringame = double(b(10:13)) ~= 0;
d.demo_p = 13;                              % the bytes read so far
if d.playeringame(2)
    d.netgame = true;
    d.netdemo = true;
end
G_InitNew(d, skill, episode, map);
d.usergame = false;
d.demoplayback = true;
d.demofinished = false;
end
