function G_WriteDemoTiccmd(d, p)
%G_WRITEDEMOTICCMD  Store this tic's command in the demo, and read it back.
if d.gamekeydown(double('q') + 1)           % press q to end demo recording
    G_CheckDemoStatus(d);
    if d.quitting, return; end
end
at = d.demo_p;
d.demodata(at + 1) = uint8(mod(d.cmd_forwardmove(p), 256));
d.demodata(at + 2) = uint8(mod(d.cmd_sidemove(p), 256));
d.demodata(at + 3) = uint8(mod(floor((d.cmd_angleturn(p) + 128) / 256), 256));
d.demodata(at + 4) = uint8(d.cmd_buttons(p));
if at > d.demoend - 16
    % no more space
    G_CheckDemoStatus(d);
    return;
end
G_ReadDemoTiccmd(d, p);                     % make SURE it is exactly the same
end
