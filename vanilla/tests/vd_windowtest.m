function vd_windowtest()
%VD_WINDOWTEST  The window with a test picture, its events and hashes, and speed.
%   Runs the callbacks directly. The real pointer is not moved and no key is pressed.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
vd_path();
ref = fullfile(fileparts(fileparts(root)), 'matlab-doom-ref');
T = load(fullfile(root, 'data', 'doomdata.mat'));
E = T.E;

% ---- Hashes against the reference program's frames file ----
d = DoomState();
d.E = E;
d.fakeclock = true;
framesFile = fullfile(ref, 'trace', 'demo1.frames.txt');
if isfile(framesFile)
    hashCheck(d, ref, framesFile);
else
    disp('No reference frames: hashes not checked.');
end
% The fake clock opens no window, and shows nothing.
I_InitGraphics(d);
assert(isempty(d.i_fig));

% The test script of keys, like the reference's REFKEYS and REFQUIT, and the fake clock.
d.i_keyscript = [0 1 13; 0 0 13; 5 1 27];
d.i_quittic = 5;
I_StartTic(d);
assert(d.eventhead == 2 && d.ev_type(1) == E.ev_keydown && d.ev_type(2) == E.ev_keyup && d.ev_data1(1) == 13);
assert(~d.quitting);
d.gametic = 5;
I_StartTic(d);
assert(d.eventhead == 3 && d.ev_data1(3) == 27 && d.quitting);
assert(I_GetTime(d) == 0 && I_GetTime(d) == 1);

% ---- Key mapping ----
d = DoomState();
d.E = E;
pairs = {'leftarrow', E.KEY_LEFTARROW; 'rightarrow', E.KEY_RIGHTARROW; 'uparrow', E.KEY_UPARROW; ...
    'downarrow', E.KEY_DOWNARROW; 'escape', 27; 'return', 13; 'tab', 9; 'f1', 187; 'f10', 196; 'f11', 215; ...
    'f12', 216; 'backspace', 127; 'delete', 127; 'pause', 255; 'equal', 61; 'hyphen', 45; 'shift', 182; ...
    'control', 157; 'alt', 184; 'space', 32; 'a', 97; 'z', 122; '1', 49; 'comma', 44; 'period', 46; ...
    'slash', 47; 'semicolon', 59; 'quote', 39; 'leftbracket', 91; 'rightbracket', 93; 'windows', 0; 'home', 0};
for k = 1:size(pairs, 1)
    got = xlatekey(d, struct('Key', pairs{k, 1}));
    assert(got == pairs{k, 2}, 'vd_windowtest:key', '%s gives %d.', pairs{k, 1}, got);
end

% Held keys repeat in Windows: only the first press is an event.
I_OnKeyDown(d, struct('Key', 'a'));
I_OnKeyDown(d, struct('Key', 'a'));
I_OnKeyDown(d, struct('Key', 'a'));
I_OnKeyUp(d, struct('Key', 'a'));
I_OnKeyDown(d, struct('Key', 'a'));
assert(isequal(d.i_evq, [E.ev_keydown 97 0 0; E.ev_keyup 97 0 0; E.ev_keydown 97 0 0]));
I_OnKeyUp(d, struct('Key', 'a'));
d.i_evq = zeros(0, 4);

% ---- Window: opens, draws fast, takes the palette ----
I_InitGraphics(d);
assert(~isempty(d.i_fig) && isvalid(d.i_fig));
pos = get(d.i_fig, 'Position');
assert(abs(pos(3) / pos(4) - 4 / 3) < 0.01, 'vd_windowtest:aspect', 'The window is not 4:3.');
assert(isequal(size(get(d.i_im, 'CData')), [200 320]));
pal = uint8(mod(0:767, 256));
I_SetPalette(d, pal);
got = get(d.i_fig, 'Colormap');
assert(size(got, 1) == 256 && abs(got(2, 1) - 3 / 255) < 1e-9, 'vd_windowtest:palette', 'Wrong colormap.');

N = 150;
frames = cell(1, 8);
for k = 1:8
    frames{k} = uint8(mod((1:200)' * (1:320) + k * 37, 256));
end
times = zeros(1, N);
for k = 1:N
    d.scr0 = frames{mod(k, 8) + 1};
    t = tic;
    I_FinishUpdate(d);
    times(k) = toc(t);
end
assert(isequal(get(d.i_im, 'CData'), d.scr0), 'vd_windowtest:cdata', 'Picture not shown.');
fprintf('I_FinishUpdate: median %.1f ms, slowest %.1f ms\n', median(times) * 1000, max(times) * 1000);
t = tic;
for k = 1:30
    I_SetPalette(d, pal);
    drawnow;
end
fprintf('I_SetPalette and drawnow: %.1f ms\n', toc(t) / 30 * 1000);

% ---- Mouse, with a fake pointer ----
d.i_fakepointer = [0 0];
set(d.i_fig, 'SelectionType', 'normal');
I_OnButtonDown(d);      % grabs, and is not a game button
assert(d.i_grabbed && isempty(d.i_evq));
assert(isequal(get(d.i_fig, 'Pointer'), 'custom'));
d.i_fakepointer = d.i_center + [10 -3];
d.i_evq = zeros(0, 4);
head = d.eventhead;
I_StartTic(d);
assert(d.eventhead == head + 1 && d.ev_type(head + 1) == E.ev_mouse && d.ev_data2(head + 1) == 40 ...
    && d.ev_data3(head + 1) == -12, 'vd_windowtest:mouse', 'Mouse units wrong.');
assert(isequal(d.i_fakepointer, d.i_center));
I_StartTic(d);
assert(d.eventhead == head + 1);    % it did not move
I_OnButtonDown(d);              % left button
assert(isequal(d.i_evq, [E.ev_mouse 1 0 0]));
set(d.i_fig, 'SelectionType', 'alt');
I_OnButtonDown(d);              % right button too
assert(isequal(d.i_evq(end, :), [E.ev_mouse 5 0 0]));
I_OnButtonUp(d);
assert(isequal(d.i_evq(end, :), [E.ev_mouse 0 0 0]));
d.i_evq = zeros(0, 4);

% Alt is the strafe key: pressing it keeps the mouse, with another key or for a moment.
I_OnKeyDown(d, struct('Key', 'alt'));
assert(d.i_grabbed, 'vd_windowtest:alt', 'Alt let go of the mouse.');
assert(isequal(d.i_evq, [E.ev_keydown 184 0 0]));
I_OnKeyDown(d, struct('Key', 'uparrow'));
pause(1.1);
I_StartTic(d);
assert(d.i_grabbed, 'vd_windowtest:alt', 'Strafing for a second let go of the mouse.');
I_OnKeyUp(d, struct('Key', 'uparrow'));
I_OnKeyUp(d, struct('Key', 'alt'));
I_StartTic(d);

% Alt alone for a second is Alt+Tab: the mouse comes back and no key stays held.
I_OnKeyDown(d, struct('Key', 'w'));
I_OnKeyDown(d, struct('Key', 'alt'));
I_StartTic(d);
assert(d.i_grabbed);
pause(1.1);
I_StartTic(d);
assert(~d.i_grabbed && isequal(get(d.i_fig, 'Pointer'), 'arrow'), 'vd_windowtest:alttab', 'Alt+Tab kept the mouse.');
assert(~any(d.i_keydown), 'vd_windowtest:alttab', 'A key stayed held after Alt+Tab.');
assert(isempty(d.i_alttimer));

% A click on coming back takes the mouse, and lets go of any key still marked as held.
d.i_keydown(97) = true;
d.i_evq = zeros(0, 4);
set(d.i_fig, 'SelectionType', 'normal');
I_OnButtonDown(d);
assert(d.i_grabbed && ~any(d.i_keydown));
assert(isequal(d.i_evq, [E.ev_keyup 97 0 0]));

% The Windows key leaves too.
d.i_keydown(97) = true;
d.i_evq = zeros(0, 4);
I_OnKeyDown(d, struct('Key', 'windows'));
assert(~d.i_grabbed && ~any(d.i_keydown));
set(d.i_fig, 'SelectionType', 'normal');
I_OnButtonDown(d);

% MATLAB's click types with modifiers, and the second press of a double click.
d.i_evq = zeros(0, 4);
d.i_keydown(E.KEY_RSHIFT) = true;
set(d.i_fig, 'SelectionType', 'extend');
I_OnButtonDown(d);
assert(isequal(d.i_evq(end, :), [E.ev_mouse 1 0 0]), 'vd_windowtest:click', 'Shift + left is not the left button.');
I_OnButtonUp(d);
d.i_keydown(E.KEY_RSHIFT) = false;
I_OnButtonDown(d);
assert(isequal(d.i_evq(end, :), [E.ev_mouse 2 0 0]), 'vd_windowtest:click', 'The middle button is wrong.');
I_OnButtonUp(d);
d.i_keydown(E.KEY_RCTRL) = true;
set(d.i_fig, 'SelectionType', 'alt');
I_OnButtonDown(d);
assert(isequal(d.i_evq(end, :), [E.ev_mouse 1 0 0]), 'vd_windowtest:click', 'Ctrl + left is not the left button.');
I_OnButtonUp(d);
d.i_keydown(E.KEY_RCTRL) = false;
I_OnButtonDown(d);
assert(isequal(d.i_evq(end, :), [E.ev_mouse 4 0 0]), 'vd_windowtest:click', 'The right button is wrong.');
I_OnButtonUp(d);
set(d.i_fig, 'SelectionType', 'open');
I_OnButtonDown(d);
assert(isequal(d.i_evq(end, :), [E.ev_mouse 4 0 0]), 'vd_windowtest:click', 'A double click changed the button.');
I_OnButtonUp(d);

% Shift + digit gives the digit's code, on press and release.
assert(xlatekey(d, struct('Key', '!')) == 49 && xlatekey(d, struct('Key', ')')) == 48);

d.i_evq = zeros(0, 4);
I_OnKeyDown(d, struct('Key', 'escape'));
assert(~d.i_grabbed);
d.i_fakepointer = [];

% ---- Closing the window ends the game and keeps the settings ----
d.savedir = tempname;
mkdir(d.savedir);
fig = d.i_fig;
close(fig);
assert(d.quitting && ~isvalid(fig) && isempty(d.i_fig));
I_FinishUpdate(d);              % harmless now
I_ShutdownGraphics(d);
disp('windowtest OK');
end

function hashCheck(d, ref, framesFile)
% Frames dumped by the reference, and the lines it wrote for them.
dumpDir = fullfile(ref, 'dump', 'demo1');
lines = readmatrix(framesFile, 'FileType', 'text', 'Delimiter', ' ');
checked = 0;
for k = 1:size(lines, 1)
    frame = lines(k, 1);
    file = fullfile(dumpDir, sprintf('f%06d.raw', frame));
    if ~isfile(file), continue; end
    fid = fopen(file, 'rb');
    raw = fread(fid, 64000, '*uint8');
    fclose(fid);
    d.scr0 = reshape(raw, 320, 200)';
    n = d.frameCounter;
    I_FinishUpdate(d);
    assert(d.frameCounter == n + 1);
    assert(d.pixelSum == lines(k, 6), 'vd_windowtest:hash', 'Frame %d: pixel hash %d, reference %d.', frame, d.pixelSum, lines(k, 6));
    checked = checked + 1;
end
assert(checked > 0, 'vd_windowtest:hash', 'No frame dumped.');
fprintf('Pixel hash equals the reference on %d frames.\n', checked);
wad = fullfile(ref, 'wad', 'doom1.wad');
s = G_NewState(wad);
s.fakeclock = true;
I_SetPalette(s, W_CacheLumpName(s, 'PLAYPAL'));
assert(s.paletteSum == lines(1, 5), 'vd_windowtest:hash', 'Palette hash %d, reference %d.', s.paletteSum, lines(1, 5));
disp('Palette hash equals the reference.');
end
