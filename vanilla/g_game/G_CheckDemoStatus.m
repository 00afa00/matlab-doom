function done = G_CheckDemoStatus(d)
%G_CHECKDEMOSTATUS  Called after a death or level completion to allow demos to be cleaned up.
%   Returns true if a new demo loop action will take place. d.demofinished tells callers the
%   demo has ended; where C's I_Error ends the program, d.quitting is set.
d.demofinished = true;
done = false;
if ~d.ui_ready, return; end                 % the logic-only demo test stops here

if d.timingdemo
    endtime = I_GetTime(d);
    fprintf('timed %d gametics in %d realtics\n', d.gametic, endtime - d.starttime);
    d.quitting = true;
    return;
end

if d.demoplayback
    if d.singledemo
        I_Quit(d);
        return;
    end
    d.demoplayback = false;
    d.netdemo = false;
    d.netgame = false;
    d.deathmatch = 0;
    d.playeringame(2:4) = false;
    d.respawnparm = false;
    d.fastparm = false;
    d.nomonsters = false;
    d.consoleplayer = 1;
    D_AdvanceDemo(d);
    done = true;
    return;
end

if d.demorecording
    d.demodata(d.demo_p + 1) = 128;         % DEMOMARKER
    M_WriteFile(d, fullfile(d.savedir, d.demoname), d.demodata(1:d.demo_p + 1));
    d.demorecording = false;
    fprintf('Demo %s recorded\n', d.demoname);
    d.quitting = true;
end
end
