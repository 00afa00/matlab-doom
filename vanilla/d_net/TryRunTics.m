function TryRunTics(d)
%TRYRUNTICS  Single player: run as many tics as the clock has advanced since the last pass,
%   at most BACKUPTICS / 2 - 1 as in C, waiting for the first if the clock has not moved.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

entertic = fix(I_GetTime(d) / d.ticdup);
while entertic <= d.oldentertics
    pause(0.001);
    entertic = fix(I_GetTime(d) / d.ticdup);
end
counts = min(entertic - d.oldentertics, 5);
d.oldentertics = entertic;

for n = 1:counts
    I_StartTic(d);
    D_ProcessEvents(d);
    if d.quitting, return; end
    p = d.consoleplayer;
    k = mod(d.maketic, 12) + 1;
    [d.netcmd_forwardmove(p, k), d.netcmd_sidemove(p, k), d.netcmd_angleturn(p, k), ...
        d.netcmd_buttons(p, k), d.netcmd_chatchar(p, k)] = G_BuildTiccmd(d);
    d.maketic = d.maketic + 1;
    if d.advancedemo
        D_DoAdvanceDemo(d);
    end
    M_Ticker(d);
    G_Ticker(d);
    if d.quitting, return; end
    d.gametic = d.gametic + 1;
end
end
