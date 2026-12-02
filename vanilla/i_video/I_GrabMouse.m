function I_GrabMouse(d)
%I_GRABMOUSE  Hides the pointer and sends it to the middle of the window. I_StartTic then counts
%   how far it moved each tic and sends it back. d.i_fakepointer replaces the real one in tests.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if isempty(d.i_fig) || d.i_grabbed, return; end
try
    pos = get(d.i_fig, 'Position');
    center = pos(1:2) + pos(3:4) / 2;
    if isempty(d.i_fakepointer)
        set(0, 'PointerLocation', center);
        center = get(0, 'PointerLocation');
    else
        d.i_fakepointer = center;
    end
    d.i_center = center;
    set(d.i_fig, 'Pointer', 'custom', 'PointerShapeCData', nan(16, 16));
    d.i_grabbed = true;
catch
    d.i_grabbed = false;
end
end
