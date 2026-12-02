function P_StartButton(d, line, w, texture, time)
%P_STARTBUTTON  Start a button counting down till it turns off.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% See if button is already pressed
for i = 1:E.MAXBUTTONS
    if d.btn_btimer(i) ~= 0 && d.btn_line(i) == line
        return;
    end
end

for i = 1:E.MAXBUTTONS
    if d.btn_btimer(i) == 0
        d.btn_line(i) = line;
        d.btn_where(i) = w;
        d.btn_btexture(i) = texture;
        d.btn_btimer(i) = time;
        d.btn_soundorg(i) = d.ln_frontsector(line);
        return;
    end
end

error('doom:P_StartButton', 'P_StartButton: no button slots left!');
end
