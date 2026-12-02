function wd_soundtest()
%WD_SOUNDTEST  Tests for sound: the lumps, what the game asks for, and starting playback.
%   A test cannot hear anything. It checks that the right sounds are asked for and
%   that playback starts without holding up the game, not how it sounds.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
wad = fullfile(here, '..', '..', 'wad', 'freedoom1.wad');

%% --- The lumps ---
S = wd_soundlumps(wad);
assert(S.effects.Count == 69, 'expected 69 effects, found %d', S.effects.Count);
pistol = S.effects('DSPISTOL');
assert(pistol.rate == 22050 && numel(pistol.samples) == 11026 - 32, 'DSPISTOL decoded wrongly');
assert(isa(pistol.samples, 'uint8'));
assert(S.music.Count == 41, 'expected 41 music lumps, found %d', S.music.Count);
for e = 1:4
    for m = 1:9
        assert(isKey(S.music, sprintf('D_E%dM%d', e, m)), 'no music for E%dM%d', e, m);
    end
end
fprintf('lumps: %d effects, %d music\n', S.effects.Count, S.music.Count);

%% --- Every sound the rules name exists in the WAD ---
L = wd_loadwad(wad, 'E1M1');
I = L.info;
named = [I.weapSfx, I.boomSfx];
for k = 1:numel(I.mon)
    named = [named, flat(I.mon(k).sndSee), {I.mon(k).sndAttack, I.mon(k).sndMelee, I.mon(k).sndPain}, flat(I.mon(k).sndDeath)]; %#ok<AGROW>
end
named = unique(named(~cellfun(@isempty, named)));
for k = 1:numel(named)
    assert(isKey(S.effects, named{k}), 'the rules name %s, which is not in the WAD', named{k});
end
fprintf('rules: all %d named sounds exist\n', numel(named));

%% --- What the game asks for ---
far = struct('x', L.startX, 'y', L.startY, 'ang', L.startAng, 'z', L.secFloor(wd_sector(L, L.startX, L.startY)) + 41);
W = wd_newworld();
[~, ~, q] = wd_combat(L, W, far, 'init');

% A door, opening and then closing again.
d = find(L.lnSpecial == 1 & L.lnSecB > 0, 1);
[M, Wd] = wd_specials('activate', L, wd_newworld(), q, d);
assert(any(strcmp(Wd.sfx(:, 1), 'DSDOROPN')), 'a door opened silently');
heard = {};
for t = 1:35 * 8
    Wd.sfx = cell(0, 3);
    [M, Wd] = wd_specials('tick', M, Wd, q, 1/35);
    heard = [heard; Wd.sfx(:, 1)]; %#ok<AGROW>
end
assert(any(strcmp(heard, 'DSDORCLS')), 'a door closed silently');
disp('door: open and close sounds');

% A lift.
Ml = wd_loadwad(wad, 'E1M2');
lifts = find(strcmp({Ml.info.lines(Ml.lnSpecial + 1).action}', 'lift') & Ml.lnTag > 0, 1);
if isempty(lifts)
    disp('lift: none on this map, skipped');
else
    fm = struct('x', Ml.startX, 'y', Ml.startY, 'ang', 0, 'z', 0);
    [Ml, Wl] = wd_specials('activate', Ml, wd_newworld(), fm, lifts);
    assert(any(strcmp(Wl.sfx(:, 1), 'DSPSTART')), 'a lift started silently');
    disp('lift: start sound');
end

% Firing the pistol.
Wf = wd_newworld();
qf = q;
Lf = L;
Lf.things.mon(:) = 0;   % nothing else makes a sound, and the first shot is all that matters
for t = 1:40
    [Lf, Wf, qf] = wd_combat(Lf, Wf, qf, 'tick', struct('tics', 1, 'fire', true, 'slot', 0, 'moving', false));
    if ~isempty(Wf.sfx), break; end
end
assert(~isempty(Wf.sfx) && any(strcmp(Wf.sfx(:, 1), 'DSPISTOL')), 'the pistol fired silently');
assert(isempty(Wf.sfx{find(strcmp(Wf.sfx(:, 1), 'DSPISTOL'), 1), 2}), 'the player''s own sound has a place');
disp('weapon: pistol sound');

% Picking up an item.
T = L.things;
item = find(T.item > 0 & L.info.itemData(max(T.item, 1), 1) == 1, 1);
assert(~isempty(item), 'no ammo on E1M1');
q2 = q; q2.x = T.x(item); q2.y = T.y(item); q2.z = L.secFloor(T.sec(item)) + 41; q2.ammo = q2.ammo * 0;
[~, Wi] = wd_combat(L, wd_newworld(), q2, 'tick', struct('tics', 1, 'fire', false, 'slot', 0, 'moving', false));
assert(any(strcmp(Wi.sfx(:, 1), 'DSITEMUP')), 'an item was picked up silently');
disp('item: pickup sound');

% A monster dying, heard from where it stands.
target = find(T.mon > 0 & T.type ~= L.info.barrelType, 1);
Lk = L;
Lk.things.hp(target) = 1;
q3 = q;
q3.x = T.x(target) - 40; q3.y = T.y(target); q3.ang = 0; q3.z = L.secFloor(T.sec(target)) + 41;
q3.w = 4; q3.owned(4) = true; q3.ammo(2) = 50;
Wk = wd_newworld();
got = false;
for t = 1:60
    [Lk, Wk, q3] = wd_combat(Lk, Wk, q3, 'tick', struct('tics', 1, 'fire', true, 'slot', 0, 'moving', false));
    death = flat(I.mon(T.mon(target)).sndDeath);
    if any(ismember(Wk.sfx(:, 1), death))
        got = true;
        k = find(ismember(Wk.sfx(:, 1), death), 1);
        assert(Wk.sfx{k, 2} == T.x(target), 'the death sound is in the wrong place');
        break;
    end
    Wk.sfx = cell(0, 3);
end
assert(got, 'a monster died silently');
disp('monster: death sound at its position');

% The queue stays short when nothing empties it.
Wq = wd_newworld();
Mq = L;
for t = 1:200
    [Mq, Wq] = wd_specials('activate', Mq, Wq, q, d);
end
assert(size(Wq.sfx, 1) <= 32, 'the queue grew to %d', size(Wq.sfx, 1));

%% --- A sound does not change the game ---
% The same moves give the same result with an empty queue or a full one.
rng(5, 'twister');
[La, ~, qa] = wd_combat(L, wd_newworld(), q, 'tick', struct('tics', 20, 'fire', true, 'slot', 0, 'moving', false));
rng(5, 'twister');
Wfull = wd_newworld();
Wfull.sfx = repmat({'DSPISTOL', [], []}, 32, 1);
[Lb, ~, qb] = wd_combat(L, Wfull, q, 'tick', struct('tics', 20, 'fire', true, 'slot', 0, 'moving', false));
assert(isequaln(qa.ammo, qb.ammo) && isequaln(La.things.hp, Lb.things.hp), 'the queue changed the game');
disp('queue: does not change the game');

%% --- Silent mode does nothing and needs nothing ---
A0 = wd_sound('none', []);
A0 = wd_sound('music', A0, 'E1M1');
A0 = wd_sound('play', A0, {'DSPISTOL', [], []}, q);
A0 = wd_sound('toggleMusic', A0);
wd_sound('close', A0);
disp('silent: every command is safe');

%% --- Real playback, where this machine has a sound device ---
t0 = tic;
A = wd_sound('init', [], wad);
openMs = toc(t0) * 1000;
if ~A.on
    disp('playback: no sound device here, not tested');
else
    A = wd_sound('music', A, 'E1M1');
    assert(A.sequencer.isRunning(), 'the music did not start');
    times = zeros(1, 200);
    names = keys(A.clips);
    for k = 1:numel(times)
        t1 = tic;
        wd_sound('play', A, {names{mod(k, numel(names)) + 1}, [], []; 'DSPISTOL', q.x + 300, q.y}, q);
        times(k) = toc(t1) * 1000;
    end
    assert(strcmp(names{1}, 'DSBAREXP') || isKey(A.clips, names{1}));
    fprintf('playback: open %.0f ms, starting two sounds: median %.2f ms, worst %.1f ms\n', ...
        openMs, median(times), max(times));
    assert(median(times) < 8, 'starting sounds takes %.1f ms, too long for a frame', median(times));
    A = wd_sound('toggleMusic', A);
    assert(~A.sequencer.isRunning(), 'the music did not stop');
    A = wd_sound('toggleMusic', A);
    assert(A.sequencer.isRunning(), 'the music did not start again');
    wd_sound('close', A);
    assert(~A.sequencer.isOpen(), 'the music was left open');
    clip = A.clips('DSPISTOL');
    assert(~clip.isOpen(), 'a sound was left open');
    disp('playback: music starts, toggles and closes');
end
disp('soundtest OK');
end

function c = flat(x)
if iscell(x), c = x(:)'; else, c = {x}; end
end
