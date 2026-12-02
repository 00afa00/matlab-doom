function vd_makekeys(which)
%VD_MAKEKEYS  Find key scripts that finish a level, for vd_gametests. Writes tests/keys/*.txt.
%   Plays with no clipping and no dying, turning towards a target and walking to it, keeping
%   the keys it pressed, on the same fake clock as the reference. Only needed if the files
%   are lost, or to make only some: vd_makekeys({'secret'}).

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(fileparts(here));
vd_path();
ref = vd_refrun();
out = fullfile(here, 'keys');
if ~isfolder(out), mkdir(out); end
share = fullfile(ref, 'wad', 'doom1.wad');
free = fullfile(ref, 'wad', 'free', 'doomu.wad');
jobs = {'exit_e1m1', share, '1', '1'; 'finale_e1m8', share, '1', '8'; ...
    'secret_e1m3', share, '1', '3'; 'exit_e1m9', share, '1', '9'; ...
    'free_e1m8', free, '1', '8'; 'free_e2m8', free, '2', '8'; 'free_e3m8', free, '3', '8'; ...
    'free_e4m8', free, '4', '8'; 'free_e4m1', free, '4', '1'; 'free_e2m9', free, '2', '9'};
for k = 1:size(jobs, 1)
    if nargin >= 1 && ~any(contains(jobs{k, 1}, which)), continue; end
    try
        exitLevel(jobs{k, 2}, {'-warp', jobs{k, 3}, jobs{k, 4}, '-skill', '2'}, ...
            fullfile(out, [jobs{k, 1} '.txt']), startsWith(jobs{k, 1}, 'secret'));
    catch e
        fprintf('%s: %s\n', jobs{k, 1}, e.message);
    end
end
end

function exitLevel(wad, args, file, secret)
RIGHT = 174; LEFT = 172; UP = 173;
d = G_NewState();
d.iwadpath = wad;
d.savedir = tempname;
d.singletics = true;
d.fakeclock = true;
evalc('D_DoomMain(d, args);');
keys = zeros(0, 3);
    function press(tic, down, code)
        row = [tic, down, code];
        keys(end + 1, :) = row;
        d.i_keyscript(end + 1, :) = row;
    end
% Cheats, typed from the first tic: no clipping and no dying from monsters.
t = 2;
for c = double('iddqdidspispopdidkfa')
    press(t, 1, c);
    press(t + 1, 0, c);
    t = t + 2;
end
held = 0;
    function hold(code)
        % The one movement key that should be down now.
        if held == code, return; end
        if held, press(d.gametic, 0, held); end
        if code, press(d.gametic, 1, code); end
        held = code;
    end
tx = [];
firing = false;
for n = 1:6000
    D_RunFrame(d);
    if d.gamestate ~= d.E.GS_LEVEL, break; end
    if isempty(tx)
        [tx, ty, uses, boss] = target(d, secret);
    end
    if d.gametic < t + 10, continue; end
    p = d.pl_mo(1);
    if boss > 0
        [tx, ty] = bossAt(d, boss);
    end
    dx = tx - d.mo_x(p);
    dy = ty - d.mo_y(p);
    dist = hypot(dx, dy) / 65536;
    want = mod(atan2(dy, dx), 2 * pi);
    have = d.mo_angle(p) / 2^32 * 2 * pi;
    delta = mod(want - have + pi, 2 * pi) - pi;
    if boss > 0 && dist < 300
        % With every weapon: the rocket launcher, firing while the boss stands in front.
        if abs(delta) > 0.1
            if delta > 0, hold(LEFT); else, hold(RIGHT); end
        else
            hold(0);
            if ~firing
                press(d.gametic, 1, 53);
                press(d.gametic + 1, 0, 53);
                press(d.gametic + 2, 1, 157);
                firing = true;
            end
        end
    elseif uses && dist < 40
        hold(0);
        if abs(delta) < 0.3 && d.gametic > t + 30
            press(d.gametic, 1, 32);
            press(d.gametic + 2, 0, 32);
            t = d.gametic;
        elseif abs(delta) >= 0.3
            if delta > 0, hold(LEFT); else, hold(RIGHT); end
        end
    elseif ~uses && dist < 16
        hold(0);                            % stand here until the sector ends the level
    elseif abs(delta) > 0.12
        if delta > 0, hold(LEFT); else, hold(RIGHT); end
    else
        hold(UP);
    end
end
hold(0);
if firing, press(d.gametic, 0, 157); end
assert(n < 6000, 'vd_makekeys:lost', 'No way to the target found.');
% Past the intermission: use, use again, and on into the next level.
base = d.gametic;
for k = 0:7
    press(base + 200 + 140 * k, 1, 32);
    press(base + 202 + 140 * k, 0, 32);
end
[~, order] = sort(keys(:, 1));
keys = keys(order, :);
fid = fopen(file, 'w');
dirs = 'ud';
for k = 1:size(keys, 1)
    fprintf(fid, '%d %c %d\n', keys(k, 1), dirs(keys(k, 2) + 1), keys(k, 3));
end
fclose(fid);
fprintf('%s: %d key events, level left at tic %d\n', file, size(keys, 1), d.gametic);
end

function [x, y] = bossAt(d, type)
t = d.th_next(1);
x = 0;
y = 0;
while t ~= 1
    if d.th_func(t) == d.E.TH_MOBJ && d.mo_type(t) == type && d.mo_health(t) > 0
        x = d.mo_x(t);
        y = d.mo_y(t);
        return;
    end
    t = d.th_next(t);
end
end

function [x, y, uses, boss] = target(d, secret)
boss = 0;
x = 0;
y = 0;
uses = false;
if d.gamemap == 8 && d.gameepisode >= 2
    % These levels end with the death of their boss.
    if d.gameepisode == 2
        boss = d.E.MT_CYBORG;
    else
        boss = d.E.MT_SPIDER;
    end
    return;
end
if secret
    specials = [51, 124, 198];
else
    specials = [11, 52, 197];
end
ln = find(ismember(d.ln_special, specials), 1);
s = find(d.sec_special == 11, 1);
if ~isempty(s) && ~secret
    % The sector's lines give a point inside it.
    lines = d.sec_linelist(d.sec_linestart(s) + (0:d.sec_linecount(s) - 1));
    x = mean(d.vx(d.ln_v1(lines)));
    y = mean(d.vy(d.ln_v1(lines)));
    uses = false;
    return;
end
assert(~isempty(ln), 'vd_makekeys:target', 'This level has no exit to walk to.');
x = (d.vx(d.ln_v1(ln)) + d.vx(d.ln_v2(ln))) / 2;
y = (d.vy(d.ln_v1(ln)) + d.vy(d.ln_v2(ln))) / 2;
uses = true;
end
