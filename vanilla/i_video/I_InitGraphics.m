function I_InitGraphics(d)
%I_INITGRAPHICS  Opens the window, with a picture 320 by 200 shown at 4:3. None with a fake clock.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.fakeclock || ~isempty(d.i_fig), return; end

% 960 by 720, or as much of that as the screen has room for.
screen = get(0, 'ScreenSize');
h = min(720, screen(4) - 100);
w = round(h * 4 / 3);
pos = [screen(1) + max(0, (screen(3) - w) / 2), screen(2) + max(0, (screen(4) - h) / 2), w, h];

pal = d.i_palette;
if isempty(pal), pal = gray(256); end
fig = figure('Name', 'MATLAB DOOM', 'NumberTitle', 'off', 'MenuBar', 'none', 'ToolBar', 'none', ...
    'Color', 'k', 'Position', pos, 'DockControls', 'off', 'Colormap', pal, ...
    'HandleVisibility', 'off', ...
    'WindowKeyPressFcn', @(~, ev) I_OnKeyDown(d, ev), ...
    'WindowKeyReleaseFcn', @(~, ev) I_OnKeyUp(d, ev), ...
    'WindowButtonDownFcn', @(~, ~) I_OnButtonDown(d), ...
    'WindowButtonUpFcn', @(~, ~) I_OnButtonUp(d), ...
    'CloseRequestFcn', @(~, ~) I_OnClose(d));
ax = axes('Parent', fig, 'Position', [0 0 1 1]);
screenData = d.scr0;
if isempty(screenData), screenData = zeros(200, 320, 'uint8'); end
im = image(ax, 'CData', screenData, 'CDataMapping', 'direct');
set(ax, 'XLim', [0.5 320.5], 'YLim', [0.5 200.5], 'YDir', 'reverse', 'Visible', 'off');
ax.Toolbar = [];
ax.Interactions = [];
d.i_fig = fig;
d.i_im = im;
drawnow;
end
