function G_ReadDemoTiccmd(d, p)
%G_READDEMOTICCMD  The next player command from the demo.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

b = d.demodata;
at = d.demo_p;
if b(at + 1) == 128
    % end of demo data stream
    G_CheckDemoStatus(d);
    return;
end
v = double(b(at + 1));
if v >= 128, v = v - 256; end
d.cmd_forwardmove(p) = v;
v = double(b(at + 2));
if v >= 128, v = v - 256; end
d.cmd_sidemove(p) = v;
% angleturn is a short in C: a byte shifted up by 8.
v = double(b(at + 3)) * 256;
if v >= 32768, v = v - 65536; end
d.cmd_angleturn(p) = v;
d.cmd_buttons(p) = double(b(at + 4));
d.demo_p = at + 4;
end
