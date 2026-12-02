function NetUpdate(d)
%NETUPDATE  Builds ticcmds for the console player. Used with singletics, where C calls it from
%   D_Display and all it does is what is below. Those commands go to localcmds, which nothing
%   reads, but input is taken, turnheld and the like change, and maketic runs ahead of
%   gametic. That is why the reference's keys act some tics late. Without singletics the clean
%   TryRunTics does all of this itself.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.singletics
    return;
end
% check time
nowtime = fix(I_GetTime(d) / d.ticdup);
newtics = nowtime - d.gametime;
d.gametime = nowtime;

if newtics <= 0                             % nothing new to update
    return;
end

if d.skiptics <= newtics
    newtics = newtics - d.skiptics;
    d.skiptics = 0;
else
    d.skiptics = d.skiptics - newtics;
    newtics = 0;
end

% build new ticcmds for console player
gameticdiv = fix(d.gametic / d.ticdup);
for i = 1:newtics
    I_StartTic(d);
    D_ProcessEvents(d);
    if d.quitting, return; end
    if d.maketic - gameticdiv >= 5          % BACKUPTICS / 2 - 1: can't hold any more
        break;
    end
    G_BuildTiccmd(d);
    d.maketic = d.maketic + 1;
end
end
