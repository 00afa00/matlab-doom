function D_RunFrame(d)
%D_RUNFRAME  One pass of the body of C's D_DoomLoop.
% frame syncronous IO operations

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

I_StartFrame(d);

% process one or more tics
if d.singletics
    I_StartTic(d);
    D_ProcessEvents(d);
    if d.quitting, return; end
    p = d.consoleplayer;
    k = mod(d.maketic, 12) + 1;
    [d.netcmd_forwardmove(p, k), d.netcmd_sidemove(p, k), d.netcmd_angleturn(p, k), ...
        d.netcmd_buttons(p, k), d.netcmd_chatchar(p, k)] = G_BuildTiccmd(d);
    if d.advancedemo
        D_DoAdvanceDemo(d);
    end
    M_Ticker(d);
    G_Ticker(d);
    if d.quitting, return; end
    d.gametic = d.gametic + 1;
    d.maketic = d.maketic + 1;
else
    TryRunTics(d);                          % will run at least one tic
    if d.quitting, return; end
end

S_UpdateSounds(d, d.pl_mo(d.consoleplayer)); % move positional sounds

% Update display, next frame, with current state.
D_Display(d);
end
