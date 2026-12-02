function results = vd_gametests(names)
%VD_GAMETESTS  The whole game against the reference program, frame by frame.
%   vd_gametests            every scenario
%   vd_gametests({'menu'})  chosen ones
%   Reference runs go to the reference's trace folder as gt_<name>.frames.txt, with their keys.
%   Scenarios whose keys need finding a way through a level use tests/keys/*.txt, which
%   vd_makekeys writes. A scenario with a field pre first runs that scenario, and both programs
%   keep their save games in a folder of their own for the main run.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(fileparts(here));
vd_path();
addpath(here);
S = scenarios(here);
if nargin >= 1
    S = S(ismember({S.name}, names));
end
results = cell(size(S));
allOk = true;
for k = 1:numel(S)
    s = S(k);
    opts = s.opts;
    r = struct('ok', true);
    if ~isempty(s.pre)
        saves = tempname;
        work = tempname;
        mkdir(saves);
        mkdir(work);
        opts.saves = saves;
        opts.work = work;
        r = runOne(s.pre, opts);
    end
    if r.ok
        r = runOne(s, opts);
    end
    if ~isempty(s.pre)
        rmdir(opts.saves, 's');
        rmdir(opts.work, 's');
    end
    r.name = s.name;
    r.state = [];
    results{k} = r;
    allOk = allOk && r.ok;
end
assert(allOk, 'vd_gametests:frames', 'A scenario differs from the reference.');
disp('gametests OK');
end

function r = runOne(s, opts)
out = fullfile(vd_refrun(), 'trace');
frames = fullfile(out, ['gt_' s.name '.frames.txt']);
if isempty(s.keysfile)
    keys = fullfile(out, ['gt_' s.name '.keys.txt']);
    writeKeys(keys, s.keys);
else
    keys = s.keysfile;
end
fprintf('--- %s: %s\n', s.name, strjoin(s.args, ' '));
if exist(frames, 'file'), delete(frames); end
ropts = struct();
if isfield(opts, 'wad'), ropts.wad = fileparts(opts.wad); end
if isfield(opts, 'work'), ropts.work = opts.work; end
vd_refrun(s.args, keys, frames, s.quit, ropts);
r = vd_framecompare(s.args, keys, frames, s.quit, opts);
end

function writeKeys(file, keys)
% keys: rows of tic, 1 down or 0 up, keycode. Sorted by tic, keeping the order within a tic.
[~, order] = sort(keys(:, 1));
keys = keys(order, :);
fid = fopen(file, 'w');
dirs = 'ud';
for k = 1:size(keys, 1)
    fprintf(fid, '%d %c %d\n', keys(k, 1), dirs(keys(k, 2) + 1), keys(k, 3));
end
fclose(fid);
end

function k = tap(tic, varargin)
% Each key pressed for 2 tics, one after another, 4 tics apart.
k = zeros(0, 3);
for i = 1:numel(varargin)
    code = varargin{i};
    if ischar(code), code = double(code); end
    for c = code(:)'
        k = [k; tic, 1, c; tic + 2, 0, c]; %#ok<AGROW>
        tic = tic + 4;
    end
end
end

function k = hold_(tic, len, code)
if ischar(code), code = double(code); end
k = [tic, 1, code; tic + len, 0, code];
end

function S = scenarios(here)
ESC = 27; ENTER = 13; UP = 173; DOWN = 175; LEFT = 172; RIGHT = 174; BKSP = 127;
F1 = 187; F2 = 188; F3 = 189; F4 = 190; F5 = 191; F7 = 193; F8 = 194; F9 = 195; F10 = 196; F6 = 192;
F11 = 215; F12 = 216; TAB = 9; PAUSE = 255; RCTRL = 157; RSHIFT = 182; RALT = 184; MINUS = 45; EQUALS = 61;
none = zeros(0, 3);
free = struct('wad', fullfile(vd_refrun(), 'wad', 'free', 'doomu.wad'));

S = scn('title', {}, none, 3000);

% Up and down the menus, over the title and a demo.
m = [tap(10, ESC, DOWN, DOWN, DOWN, UP, UP, UP)
    tap(50, DOWN, ENTER)                            % options
    tap(70, DOWN, ENTER, DOWN, ENTER, DOWN, LEFT, LEFT, RIGHT, ENTER)   % messages, detail, size
    tap(120, DOWN, DOWN, RIGHT, RIGHT, LEFT, DOWN, DOWN, ENTER)         % sensitivity, sound
    tap(160, RIGHT, LEFT, LEFT, DOWN, DOWN, RIGHT, LEFT, BKSP, BKSP)    % volumes, and back
    tap(210, DOWN, ENTER, ESC)                      % new game page, and off
    tap(230, ESC, DOWN, DOWN, DOWN, DOWN, ENTER, ENTER, ENTER)          % read this, pages 1 and 2
    tap(280, ESC, F1, ENTER, ENTER, ESC)            % help key
    tap(310, F4, RIGHT, LEFT, ESC, F3, ESC, F2, ENTER, ESC)             % sound, load, save
    tap(360, F10, 'n', F10, ESC, F10, ' ')          % quit, and no
    tap(400, ESC, 'n', DOWN, ENTER, ESC)            % new game by its letter, the ad for episode 2
    tap(430, ESC, 'q', 'x', 'n')                    % a key that does not answer
    tap(470, ESC, ENTER, DOWN, ENTER, 'x', BKSP, BKSP, BKSP, ESC)];
S(end + 1) = scn('menu', {}, m, 560);

% All the quit messages. Some are long enough to overflow C's string in M_Drawer.
q = none;
for k = 0:20
    q = [q; tap(20 + 21 * k, F10); tap(20 + 21 * k + 10, 'n')]; %#ok<AGROW>
end
S(end + 1) = scn('quitmsgs', {}, q, 480);
S(end + 1) = scn('quit', {}, tap(20, F10, 'y'), 200);

% A new game from the menu, then playing it.
g = [tap(10, ESC, ENTER, ENTER, ENTER)
    hold_(60, 40, UP); hold_(110, 12, LEFT); hold_(130, 20, RIGHT); hold_(155, 30, UP)
    tap(190, TAB, TAB); hold_(200, 15, RCTRL); hold_(230, 20, UP)
    hold_(250, 20, RSHIFT); hold_(250, 20, UP); hold_(280, 10, RALT); hold_(280, 10, LEFT)
    hold_(295, 8, ','); hold_(305, 8, '.')
    tap(320, F8, F8, F5, F11, F11, F11, F11, F11)
    tap(360, MINUS, MINUS, EQUALS, EQUALS, EQUALS, EQUALS, EQUALS, MINUS, MINUS, MINUS)
    tap(410, PAUSE); tap(430, PAUSE); tap(440, ESC, ESC); tap(450, '2', '1', ' ')
    tap(470, F7, 'n'); tap(490, F12); tap(500, TAB, 'f', 'g', 'm', 'c', '=', '-', TAB)];
S(end + 1) = scn('newgame', {}, g, 560);

% Ends a game by the menu, back to the title.
e = [tap(10, ESC, ENTER, ENTER, ENTER); tap(80, F7, 'y'); tap(120, ESC, ENTER, ENTER, DOWN, DOWN, ENTER, 'y')];
S(end + 1) = scn('endgame', {}, e, 300);

% -warp, with a monster shooting at the player, and cheats.
w = [hold_(20, 60, UP); hold_(40, 40, RCTRL); hold_(90, 30, LEFT); hold_(125, 60, UP); hold_(190, 100, RCTRL)
    tap(300, 'iddqd'); tap(330, 'idkfa'); tap(370, '3', '4', '6'); hold_(390, 40, RCTRL)
    hold_(440, 60, UP); hold_(440, 60, RCTRL)];
S(end + 1) = scn('warp', {'-warp', '1', '3', '-skill', '4'}, w, 600);
S(end + 1) = scn('nomonsters', {'-warp', '1', '2', '-skill', '1', '-nomonsters', '-fast', '-respawn'}, hold_(10, 50, UP), 120);

% Demos from start to end.
S(end + 1) = scn('demo1', {'-timedemo', 'demo1'}, none, inf);
S(end + 1) = scn('playdemo', {'-playdemo', 'demo3'}, none, inf);

% Recording a demo, ended by the key q.
S(end + 1) = scn('record', {'-record', 'tst', '-warp', '1', '1'}, [hold_(10, 40, UP); hold_(60, 10, RCTRL); tap(90, 'q')], 200);

% Changing level by the cheat.
c = [tap(20, 'idclev12'); hold_(60, 30, UP); tap(100, 'idclev19'); tap(150, 'idclev31'); hold_(200, 20, UP)];
S(end + 1) = scn('idclev', {'-warp', '1', '1', '-skill', '2'}, c, 260);

% Save, go on, load: thing lists, targets and specials as C loads them. A moving door and lift.
s = [hold_(10, 30, UP); hold_(45, 8, LEFT); hold_(60, 25, RCTRL); tap(90, ' ')
    tap(100, F2, ENTER, 's', 'a', BKSP, 'v', 'e', ENTER)
    hold_(150, 40, UP); hold_(195, 20, RCTRL)
    tap(230, F3, ENTER)
    hold_(260, 40, UP); hold_(280, 40, RCTRL)
    tap(340, F6, ENTER, 'q', ENTER); tap(380, F6, 'y'); hold_(400, 10, UP); tap(420, F9, 'y')
    hold_(450, 40, UP); tap(500, F9, 'n'); tap(520, ESC, DOWN, DOWN, ENTER, ENTER)];
S(end + 1) = scn('saveload', {'-warp', '1', '3', '-skill', '3'}, s, 600);
sl2 = [hold_(5, 300, UP); hold_(100, 200, RCTRL); tap(180, ' '); tap(310, F2, ENTER, 'z', ENTER)
    tap(360, F3, ENTER); hold_(390, 200, UP); hold_(420, 150, RCTRL)];
S(end + 1) = scn('saveload2', {'-warp', '1', '5', '-skill', '4'}, sl2, 620);

% -loadgame, from a game saved by the run before it.
keep = scn('loadgame_save', {'-warp', '1', '4', '-skill', '3'}, ...
    [hold_(5, 100, UP); tap(120, F2, ENTER, 'k', ENTER)], 200);
l = scn('loadgame', {'-loadgame', '0'}, hold_(30, 60, UP), 200);
l.pre = keep;
S(end + 1) = l;

% Levels finished, with keys found by vd_makekeys. Shareware, then the retail game.
k = fullfile(here, 'keys', 'exit_e1m1.txt');
if isfile(k), S(end + 1) = scnFile('exit', {'-warp', '1', '1', '-skill', '2'}, k, 1100, struct()); end
k = fullfile(here, 'keys', 'finale_e1m8.txt');
if isfile(k), S(end + 1) = scnFile('finale', {'-warp', '1', '8', '-skill', '2'}, k, 3200, struct()); end
k = fullfile(here, 'keys', 'secret_e1m3.txt');
if isfile(k), S(end + 1) = scnFile('secret', {'-warp', '1', '3', '-skill', '2'}, k, 1500, struct()); end
k = fullfile(here, 'keys', 'exit_e1m9.txt');
if isfile(k), S(end + 1) = scnFile('exit9', {'-warp', '1', '9', '-skill', '2'}, k, 1500, struct()); end
if isfile(free.wad)
    S(end + 1) = scnOpts('freetitle', {}, none, 1200, free);
    fin = struct('e1m8', {{'1', '8', 3500}}, 'e2m8', {{'2', '8', 3500}}, 'e3m8', {{'3', '8', 6000}}, ...
        'e4m8', {{'4', '8', 3500}}, 'e4m1', {{'4', '1', 1500}}, 'e2m9', {{'2', '9', 1500}});
    for f = fieldnames(fin)'
        k = fullfile(here, 'keys', ['free_' f{1} '.txt']);
        v = fin.(f{1});
        if isfile(k)
            S(end + 1) = scnFile(['free_' f{1}], {'-warp', v{1}, v{2}, '-skill', '2'}, k, v{3}, free); %#ok<AGROW>
        end
    end
end
end

function s = scn(name, args, keys, quit)
s = struct('name', name, 'args', {args}, 'keys', keys, 'keysfile', '', 'quit', quit, 'opts', struct(), 'pre', []);
end

function s = scnOpts(name, args, keys, quit, opts)
s = scn(name, args, keys, quit);
s.opts = opts;
end

function s = scnFile(name, args, file, quit, opts)
s = scn(name, args, zeros(0, 3), quit);
s.keysfile = file;
s.opts = opts;
end
