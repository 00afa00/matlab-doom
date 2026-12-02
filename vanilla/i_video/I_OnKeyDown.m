function I_OnKeyDown(d, ev)
%I_ONKEYDOWN  A key press in the window. Windows repeats a held key: only the first counts.
%   Esc and the Windows key give the mouse back. Alt does not, because it is the strafe key.
%   I_StartTic gives it back if Alt stays down alone, which is what Alt+Tab looks like here.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if strcmp(ev.Key, 'windows')
    I_ReleaseMouse(d);
    I_ClearKeys(d);
    return;
end
key = xlatekey(d, ev);
if key == 0, return; end
if key == d.E.KEY_ESCAPE, I_ReleaseMouse(d); end
if key == d.E.KEY_RALT
    if ~d.i_keydown(key), d.i_alttimer = tic; end
else
    d.i_alttimer = [];                      % another key: Alt is being used to strafe
end
if ~d.i_keydown(key)
    d.i_keydown(key) = true;
    I_QueueEvent(d, d.E.ev_keydown, key, 0, 0);
end
end
