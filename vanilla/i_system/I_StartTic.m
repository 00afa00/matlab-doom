function I_StartTic(d)
%I_STARTTIC  Hands the window's waiting events, and the mouse's movement, to D_PostEvent.
%   In a test, d.i_keyscript has rows [gametic down keycode] and d.i_quittic is a gametic, doing
%   what REFKEYS and REFQUIT do in the reference program.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.fakeclock
    E = d.E;
    while ~isempty(d.i_keyscript) && d.i_keyscript(1, 1) <= d.gametic
        if d.i_keyscript(1, 2)
            D_PostEvent(d, E.ev_keydown, d.i_keyscript(1, 3), 0, 0);
        else
            D_PostEvent(d, E.ev_keyup, d.i_keyscript(1, 3), 0, 0);
        end
        d.i_keyscript(1, :) = [];
    end
    if d.gametic >= d.i_quittic, d.quitting = true; end
end

% Alt held alone for a second is someone leaving with Alt+Tab, whose release is never seen.
if ~isempty(d.i_alttimer) && toc(d.i_alttimer) > 1
    I_ReleaseMouse(d);
    I_ClearKeys(d);
end

if d.i_grabbed
    if isempty(d.i_fakepointer)
        where = get(0, 'PointerLocation');
    else
        where = d.i_fakepointer;
    end
    moved = where - d.i_center;
    if any(moved)
        % C's units: pixels << 2, with up positive. PointerLocation counts upwards already.
        I_QueueEvent(d, d.E.ev_mouse, d.i_buttons, moved(1) * 4, moved(2) * 4);
        if isempty(d.i_fakepointer)
            set(0, 'PointerLocation', d.i_center);
            d.i_center = get(0, 'PointerLocation');
        else
            d.i_fakepointer = d.i_center;
        end
    end
end

while ~isempty(d.i_evq)
    % Taken one by one, as D_PostEvent may lead to a callback adding more behind it.
    ev = d.i_evq(1, :);
    d.i_evq(1, :) = [];
    D_PostEvent(d, ev(1), ev(2), ev(3), ev(4));
end
end
