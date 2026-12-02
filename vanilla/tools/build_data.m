function build_data(srcDir, outFile)
%BUILD_DATA  Turn Doom's C tables into data/doomdata.mat.
%   build_data('...\linuxdoom-1.10', 'data\doomdata.mat') reads tables.c, info.c, info.h,
%   sounds.h, p_mobj.h, m_random.c and d_items.c. The tables are never typed by hand, so
%   a mistake in copying them cannot happen. Only needed if the .mat file is lost.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

D = struct();
E = struct();

%% ---- Enums, in their C order, so their numbers match ----
info = fileread(fullfile(srcDir, 'info.h'));
E = addEnum(E, info, 'SPR_\w+', 'NUMSPRITES');
E = addEnum(E, info, 'S_\w+', 'NUMSTATES');
E = addEnum(E, info, 'MT_\w+', 'NUMMOBJTYPES');
E = addEnum(E, fileread(fullfile(srcDir, 'sounds.h')), 'sfx_\w+', 'NUMSFX');
E = addEnum(E, fileread(fullfile(srcDir, 'sounds.h')), 'mus_\w+', 'NUMMUSIC');
E = addList(E, {'GS_LEVEL', 'GS_INTERMISSION', 'GS_FINALE', 'GS_DEMOSCREEN'});
E = addList(E, {'ga_nothing', 'ga_loadlevel', 'ga_newgame', 'ga_loadgame', 'ga_savegame', ...
    'ga_playdemo', 'ga_completed', 'ga_victory', 'ga_worlddone', 'ga_screenshot'});
E = addList(E, {'PST_LIVE', 'PST_DEAD', 'PST_REBORN'});
E = addList(E, {'sk_baby', 'sk_easy', 'sk_medium', 'sk_hard', 'sk_nightmare'});
E = addList(E, {'it_bluecard', 'it_yellowcard', 'it_redcard', 'it_blueskull', 'it_yellowskull', ...
    'it_redskull', 'NUMCARDS'});
E = addList(E, {'wp_fist', 'wp_pistol', 'wp_shotgun', 'wp_chaingun', 'wp_missile', 'wp_plasma', ...
    'wp_bfg', 'wp_chainsaw', 'wp_supershotgun', 'NUMWEAPONS', 'wp_nochange'});
E = addList(E, {'am_clip', 'am_shell', 'am_cell', 'am_misl', 'NUMAMMO', 'am_noammo'});
E = addList(E, {'pw_invulnerability', 'pw_strength', 'pw_invisibility', 'pw_ironfeet', ...
    'pw_allmap', 'pw_infrared', 'NUMPOWERS'});
E = addList(E, {'ST_HORIZONTAL', 'ST_VERTICAL', 'ST_POSITIVE', 'ST_NEGATIVE'});
E = addList(E, {'BOXTOP', 'BOXBOTTOM', 'BOXLEFT', 'BOXRIGHT'});
E = addList(E, {'DI_EAST', 'DI_NORTHEAST', 'DI_NORTH', 'DI_NORTHWEST', 'DI_WEST', ...
    'DI_SOUTHWEST', 'DI_SOUTH', 'DI_SOUTHEAST', 'DI_NODIR', 'NUMDIRS'});
% p_spec.h
E = addList(E, {'top', 'middle', 'bottom'});
E = addList(E, {'up', 'down', 'waiting', 'in_stasis'});
E = addList(E, {'perpetualRaise', 'downWaitUpStay', 'raiseAndChange', 'raiseToNearestAndChange', ...
    'blazeDWUS'});
E = addList(E, {'normal', 'close30ThenOpen', 'close', 'open', 'raiseIn5Mins', 'blazeRaise', ...
    'blazeOpen', 'blazeClose'});
E = addList(E, {'lowerToFloor', 'raiseToHighest', 'lowerAndCrush', 'crushAndRaise', ...
    'fastCrushAndRaise', 'silentCrushAndRaise'});
E = addList(E, {'lowerFloor', 'lowerFloorToLowest', 'turboLower', 'raiseFloor', ...
    'raiseFloorToNearest', 'raiseToTexture', 'lowerAndChange', 'raiseFloor24', ...
    'raiseFloor24AndChange', 'raiseFloorCrush', 'raiseFloorTurbo', 'donutRaise', 'raiseFloor512'});
E = addList(E, {'build8', 'turbo16'});
E = addList(E, {'ok', 'crushed', 'pastdest'});

% MF_ flags.
text = fileread(fullfile(srcDir, 'p_mobj.h'));
tok = regexp(text, '(MF_\w+)\s*=\s*(0x[0-9a-fA-F]+|\d+)', 'tokens');
for k = 1:numel(tok), E.(tok{k}{1}) = parseNumber(tok{k}{2}); end

% Constants with the same values as the C defines.
E.FRACBITS = 16; E.FRACUNIT = 65536; E.MAXPLAYERS = 4; E.MAXINT = 2147483647; E.MININT = -2147483648;
E.ANG45 = 536870912; E.ANG90 = 1073741824; E.ANG180 = 2147483648; E.ANG270 = 3221225472;
E.FINEANGLES = 8192; E.FINEMASK = 8191; E.ANGLETOFINESHIFT = 19; E.SLOPERANGE = 2048; E.DBITS = 5;
E.MAPBLOCKUNITS = 128; E.MAPBLOCKSIZE = 8388608; E.MAPBLOCKSHIFT = 23; E.MAPBMASK = 8388607;
E.MAPBTOFRAC = 7; E.MAXRADIUS = 2097152; E.GRAVITY = 65536; E.MAXMOVE = 1966080;
E.USERANGE = 4194304; E.MELEERANGE = 4194304; E.MISSILERANGE = 134217728; E.VIEWHEIGHT = 2686976;
E.ONFLOORZ = E.MININT; E.ONCEILINGZ = E.MAXINT; E.MAXHEALTH = 100;
E.ML_BLOCKING = 1; E.ML_BLOCKMONSTERS = 2; E.ML_TWOSIDED = 4; E.ML_DONTPEGTOP = 8;
E.ML_DONTPEGBOTTOM = 16; E.ML_SECRET = 32; E.ML_SOUNDBLOCK = 64; E.ML_DONTDRAW = 128; E.ML_MAPPED = 256;
E.MTF_EASY = 1; E.MTF_NORMAL = 2; E.MTF_HARD = 4; E.MTF_AMBUSH = 8;
E.PT_ADDLINES = 1; E.PT_ADDTHINGS = 2; E.PT_EARLYOUT = 4;
E.BT_ATTACK = 1; E.BT_USE = 2; E.BT_SPECIAL = 128; E.BT_SPECIALMASK = 3; E.BT_CHANGE = 4;
E.BT_WEAPONMASK = 56; E.BT_WEAPONSHIFT = 3; E.BTS_PAUSE = 1; E.BTS_SAVEGAME = 2;
E.BTS_SAVEMASK = 28; E.BTS_SAVESHIFT = 2;
E.INVULNTICS = 1050; E.INVISTICS = 2100; E.INFRATICS = 4200; E.IRONTICS = 2100;
E.TH_MOBJ = 1; E.TH_VERTICALDOOR = 2; E.TH_FLOOR = 3; E.TH_CEILING = 4; E.TH_PLAT = 5;
E.TH_LIGHTFLASH = 6; E.TH_STROBE = 7; E.TH_GLOW = 8; E.TH_FIREFLICKER = 9;
E.NF_SUBSECTOR = 32768;
E.CF_NOCLIP = 1; E.CF_GODMODE = 2; E.CF_NOMOMENTUM = 4;
E.MO_TELEPORTMAN = 14; E.MAXANIMS = 32; E.MAXLINEANIMS = 64; E.MAX_ADJOINING_SECTORS = 20;
E.GLOWSPEED = 8; E.STROBEBRIGHT = 5; E.FASTDARK = 15; E.SLOWDARK = 35;
E.MAXSWITCHES = 50; E.MAXBUTTONS = 16; E.BUTTONTIME = 35;
E.PLATWAIT = 3; E.PLATSPEED = 65536; E.MAXPLATS = 30;
E.VDOORSPEED = 131072; E.VDOORWAIT = 150;
E.CEILSPEED = 65536; E.CEILWAIT = 150; E.MAXCEILINGS = 30;
E.FLOORSPEED = 65536;
% doomdef.h: key codes, and d_event.h: event types.
E.KEY_RIGHTARROW = 174; E.KEY_LEFTARROW = 172; E.KEY_UPARROW = 173; E.KEY_DOWNARROW = 175;
E.KEY_ESCAPE = 27; E.KEY_ENTER = 13; E.KEY_TAB = 9; E.KEY_BACKSPACE = 127; E.KEY_PAUSE = 255;
E.KEY_F1 = 187; E.KEY_F2 = 188; E.KEY_F3 = 189; E.KEY_F4 = 190; E.KEY_F5 = 191; E.KEY_F6 = 192;
E.KEY_F7 = 193; E.KEY_F8 = 194; E.KEY_F9 = 195; E.KEY_F10 = 196; E.KEY_F11 = 215; E.KEY_F12 = 216;
E.KEY_EQUALS = 61; E.KEY_MINUS = 45; E.KEY_RSHIFT = 182; E.KEY_RCTRL = 157; E.KEY_RALT = 184; E.KEY_LALT = 184;
E = addList(E, {'ev_keydown', 'ev_keyup', 'ev_mouse', 'ev_joystick'});
D.E = E;

%% ---- sprnames ----
text = fileread(fullfile(srcDir, 'info.c'));
a = regexp(text, 'sprnames\[NUMSPRITES\] = \{', 'end');
b = find(text(a:end) == '}', 1) + a - 1;
D.sprnames = regexp(text(a:b), '"(\w+)"', 'tokens');
D.sprnames = cellfun(@(c) c{1}, D.sprnames, 'UniformOutput', false);

%% ---- states ----
a = regexp(text, 'state_t\s+states\[NUMSTATES\] = \{', 'end');
b = regexp(text, 'mobjinfo_t mobjinfo\[NUMMOBJTYPES\]', 'start');
rows = regexp(text(a:b), '\{(SPR_\w+),(\d+),(-?\d+),\{(\w+)\},(S_\w+),(\d+),(\d+)\}', 'tokens');
n = numel(rows);
assert(n == E.NUMSTATES, ...
    'build_data:states', 'Read %d of %d states.', n, E.NUMSTATES);
D.st_sprite = zeros(n, 1); D.st_frame = zeros(n, 1); D.st_tics = zeros(n, 1);
D.st_action = zeros(n, 1); D.st_nextstate = zeros(n, 1); D.st_misc1 = zeros(n, 1); D.st_misc2 = zeros(n, 1);
names = {};
for k = 1:n
    r = rows{k};
    D.st_sprite(k) = E.(r{1});
    D.st_frame(k) = str2double(r{2});
    D.st_tics(k) = str2double(r{3});
    if ~strcmp(r{4}, 'NULL')
        j = find(strcmp(names, r{4}), 1);
        if isempty(j), names{end + 1} = r{4}; j = numel(names); end %#ok<AGROW>
        D.st_action(k) = j;
    end
    D.st_nextstate(k) = E.(r{5});
    D.st_misc1(k) = str2double(r{6});
    D.st_misc2(k) = str2double(r{7});
end
D.actionNames = names;

%% ---- mobjinfo ----
fieldsC = {'doomednum', 'spawnstate', 'spawnhealth', 'seestate', 'seesound', 'reactiontime', ...
    'attacksound', 'painstate', 'painchance', 'painsound', 'meleestate', 'missilestate', ...
    'deathstate', 'xdeathstate', 'deathsound', 'speed', 'radius', 'height', 'mass', 'damage', ...
    'activesound', 'flags', 'raisestate'};
blocks = regexp(text(b:end), '\{\s*//\s*(MT_\w+)(.*?)\n\s*\}', 'tokens');
nt = E.NUMMOBJTYPES;
assert(numel(blocks) == nt, 'build_data:mobjinfo', 'Read %d of %d types.', numel(blocks), nt);
for f = 1:numel(fieldsC), D.(['mi_' fieldsC{f}]) = zeros(nt, 1); end
for k = 1:nt
    lines = strsplit(strtrim(blocks{k}{2}), newline);
    assert(numel(lines) == numel(fieldsC), 'build_data:mobjinfo', '%s has %d fields.', blocks{k}{1}, numel(lines));
    for f = 1:numel(fieldsC)
        value = regexprep(lines{f}, '//.*$', '');
        value = strtrim(strrep(value, ',', ''));
        D.(['mi_' fieldsC{f}])(E.(blocks{k}{1}) + 1) = evalExpr(value, E);
    end
end

%% ---- weaponinfo ----
text = fileread(fullfile(srcDir, 'd_items.c'));
wb = regexp(text, '\{\s*//[^\n]*\n\s*(am_\w+),\s*(S_\w+),\s*(S_\w+),\s*(S_\w+),\s*(S_\w+),\s*(S_\w+)\s*\}', 'tokens');
assert(numel(wb) == E.NUMWEAPONS, 'build_data:weapons', 'Read %d weapons.', numel(wb));
wf = {'ammo', 'upstate', 'downstate', 'readystate', 'atkstate', 'flashstate'};
for f = 1:6
    D.(['wi_' wf{f}]) = cellfun(@(c) E.(c{f}), wb)';
end

%% ---- tables.c ----
text = fileread(fullfile(srcDir, 'tables.c'));
D.finetangent = cTable(text, 'int finetangent\[4096\]');
D.finesine = cTable(text, 'int finesine\[10240\]');
D.tantoangle = cTable(text, 'angle_t tantoangle\[2049\]');
assert(numel(D.finetangent) == 4096 && numel(D.finesine) == 10240 && numel(D.tantoangle) == 2049, ...
    'build_data:tables', 'A table has the wrong size.');

%% ---- m_random.c ----
text = fileread(fullfile(srcDir, 'm_random.c'));
D.rndtable = cTable(text, 'unsigned char rndtable\[256\]');
assert(numel(D.rndtable) == 256, 'build_data:random', 'Read %d random numbers.', numel(D.rndtable));

%% ---- sound names, by number ----
sfx = fieldnames(onlyPrefix(E, 'sfx_'));
D.sfxnames = sfx;

%% ---- sounds.c: the S_sfx and S_music tables ----
text = fileread(fullfile(srcDir, 'sounds.c'));
rows = regexp(text, '\{\s*"(\w+)",\s*(true|false),\s*(\d+),\s*(0|&S_sfx\[\w+\]),\s*(-?\d+),\s*(-?\d+),\s*0\s*\}', 'tokens');
assert(numel(rows) == E.NUMSFX, 'build_data:sfx', 'Read %d of %d sounds.', numel(rows), E.NUMSFX);
ns = numel(rows);
D.sfx_name = cell(ns, 1); D.sfx_singularity = zeros(ns, 1); D.sfx_priority = zeros(ns, 1); D.sfx_link = zeros(ns, 1);
D.sfx_pitch = zeros(ns, 1); D.sfx_volume = zeros(ns, 1); D.sfx_usefulness = zeros(ns, 1); D.sfx_lumpnum = zeros(ns, 1);
for k = 1:ns
    r = rows{k};
    D.sfx_name{k} = r{1};
    D.sfx_singularity(k) = strcmp(r{2}, 'true');
    D.sfx_priority(k) = str2double(r{3});
    if ~strcmp(r{4}, '0'), D.sfx_link(k) = E.(r{4}(8:end - 1)); end
    D.sfx_pitch(k) = str2double(r{5});
    D.sfx_volume(k) = str2double(r{6});
end
a = regexp(text, 'S_music\[\] =', 'end');
b = regexp(text, 'S_sfx\[\] =', 'start');
rows = regexp(text(a:b), '\{\s*"(\w+)",\s*0\s*\}', 'tokens');
assert(numel(rows) == E.NUMMUSIC - 1, 'build_data:music', 'Read %d music names.', numel(rows));
D.mus_name = [{''}; cellfun(@(c) c{1}, rows(:), 'UniformOutput', false)];
D.mus_lumpnum = zeros(E.NUMMUSIC, 1);
D.mus_handle = zeros(E.NUMMUSIC, 1);

folder = fileparts(outFile);
if ~isempty(folder) && ~isfolder(folder), mkdir(folder); end
save(outFile, '-struct', 'D');
fprintf('build_data: %d states, %d types, %d actions, %d enum values\n', n, nt, numel(names), numel(fieldnames(E)));
end

function E = addEnum(E, text, pattern, countName)
% The names in order. Each one is the first thing on its line.
tok = regexp(text, ['(?m)^\s*(' pattern ')\s*(=\s*\d+)?\s*,?\s*(//.*)?$'], 'tokens');
for k = 1:numel(tok)
    E.(tok{k}{1}) = k - 1;
end
E.(countName) = numel(tok);
end

function E = addList(E, names)
for k = 1:numel(names), E.(names{k}) = k - 1; end
end

function S = onlyPrefix(E, prefix)
S = struct();
names = fieldnames(E);
for k = 1:numel(names)
    if startsWith(names{k}, prefix), S.(names{k}) = E.(names{k}); end
end
end

function v = parseNumber(s)
if startsWith(s, '0x')
    v = hex2dec(s(3:end));
else
    v = str2double(s);
end
end

function v = evalExpr(s, E)
% An expression from info.c: names, numbers, | and *.
v = 0;
for part = strsplit(s, '|')
    factor = 1;
    for term = strsplit(strtrim(part{1}), '*')
        t = strtrim(term{1});
        if isfield(E, t)
            factor = factor * E.(t);
        else
            value = parseNumber(t);
            assert(~isnan(value), 'build_data:expr', 'Cannot read "%s".', t);
            factor = factor * value;
        end
    end
    v = v + factor;
end
end

function v = cTable(text, header)
open = regexp(text, [header '\s*=\s*\{'], 'end', 'once');
assert(~isempty(open), 'build_data:table', 'Table %s not found.', header);
close = open + find(text(open + 1:end) == '}', 1);
body = text(open + 1:close - 1);
body = regexprep(body, '//[^\n]*', '');
body = regexprep(body, '/\*.*?\*/', '');
tok = regexp(body, '-?(0x[0-9a-fA-F]+|\d+)', 'match');
v = zeros(numel(tok), 1);
for k = 1:numel(tok)
    t = tok{k};
    if t(1) == '-'
        v(k) = -parseNumber(t(2:end));
    else
        v(k) = parseNumber(t);
    end
end
end
