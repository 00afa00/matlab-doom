function D_DoomMain(d, args)
%D_DOOMMAIN  C's D_DoomMain, up to the call of D_DoomLoop, which the caller makes. D_RunFrame
%   then runs the game. d comes from G_NewState(); set d.iwadpath, d.savedir, d.singletics
%   or d.fakeclock on it first if wanted. args is a cell of strings, as on the command line.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
if nargin >= 2 || isempty(d.myargv)
    if nargin < 2, args = {}; end
    d.myargv = [{'doom'}, args(:)'];
    d.myargc = numel(d.myargv);
end
d.wadfiles = {};

FindResponseFile(d);

IdentifyVersion(d);

d.modifiedgame = false;

d.nomonsters = M_CheckParm(d, '-nomonsters') > 0;
d.respawnparm = M_CheckParm(d, '-respawn') > 0;
d.fastparm = M_CheckParm(d, '-fast') > 0;
d.devparm = d.devparm || M_CheckParm(d, '-devparm') > 0;
if M_CheckParm(d, '-altdeath')
    d.deathmatch = 2;
elseif M_CheckParm(d, '-deathmatch')
    d.deathmatch = 1;
end

if d.devparm
    fprintf('Development mode ON.\n');
end

if M_CheckParm(d, '-cdrom')
    fprintf('CD-ROM Version: default.cfg from c:\\doomdata\n');
    if ~isfolder('c:\doomdata'), mkdir('c:\doomdata'); end
    d.basedefault = 'c:/doomdata/default.cfg';
end

% turbo option
p = M_CheckParm(d, '-turbo');
if p
    scale = 200;
    if p < d.myargc - 1
        scale = cAtoi(d.myargv{p + 2});
    end
    if scale < 10, scale = 10; end
    if scale > 400, scale = 400; end
    fprintf('turbo scale: %d%%\n', scale);
    d.forwardmove = fix(d.forwardmove * scale / 100);
    d.sidemove = fix(d.sidemove * scale / 100);
end

% add any files specified on the command line with -file wadfile to the wad list
p = M_CheckParm(d, '-file');
if p
    % the parms after p are wadfile/lump names, until end of parms or another - preceded parm
    d.modifiedgame = true;                  % homebrew levels
    p = p + 1;
    while p ~= d.myargc && d.myargv{p + 1}(1) ~= '-'
        D_AddFile(d, d.myargv{p + 1});
        p = p + 1;
    end
end

p = M_CheckParm(d, '-playdemo');
if ~p
    p = M_CheckParm(d, '-timedemo');
end
if p && p < d.myargc - 1
    file = sprintf('%s.lmp', d.myargv{p + 2});
    if ~isfile(file) && isfile(fullfile(d.savedir, file))
        file = fullfile(d.savedir, file);
    end
    D_AddFile(d, file);
    fprintf('Playing demo %s.lmp.\n', d.myargv{p + 2});
end

% get skill / episode / map from parms
d.startskill = E.sk_medium;
d.startepisode = 1;
d.startmap = 1;
d.autostart = false;

p = M_CheckParm(d, '-skill');
if p && p < d.myargc - 1
    d.startskill = double(d.myargv{p + 2}(1)) - double('1');
    d.autostart = true;
end

p = M_CheckParm(d, '-episode');
if p && p < d.myargc - 1
    d.startepisode = double(d.myargv{p + 2}(1)) - double('0');
    d.startmap = 1;
    d.autostart = true;
end

% The game mode must be known to read -warp, and from the file names or the lumps.
fprintf('W_Init: Init WADfiles.\n');
mode = d.gamemode;
W_Init(d, d.wadfiles);
if ~isempty(mode), d.gamemode = mode; end

switch d.gamemode
    case 'retail'
        d_title = 'The Ultimate DOOM Startup';
    case 'shareware'
        d_title = 'DOOM Shareware Startup';
    case 'registered'
        d_title = 'DOOM Registered Startup';
    case 'commercial'
        d_title = 'DOOM 2: Hell on Earth';
    otherwise
        d_title = 'Public DOOM -';
end
fprintf('                         %s v%d.%d\n', d_title, fix(E.VERSION / 100), mod(E.VERSION, 100));

p = M_CheckParm(d, '-timer');
if p && p < d.myargc - 1 && d.deathmatch
    t = cAtoi(d.myargv{p + 2});
    if t > 1
        fprintf('Levels will end after %d minutes.\n', t);
    else
        fprintf('Levels will end after %d minute.\n', t);
    end
end

p = M_CheckParm(d, '-avg');
if p && p < d.myargc - 1 && d.deathmatch
    fprintf('Austin Virtual Gaming: Levels will end after 20 minutes\n');
end

p = M_CheckParm(d, '-warp');
if p && p < d.myargc - 1
    if strcmp(d.gamemode, 'commercial')
        d.startmap = cAtoi(d.myargv{p + 2});
    else
        d.startepisode = double(d.myargv{p + 2}(1)) - double('0');
        % C reads a null pointer here if the map is left out, and crashes.
        if p + 3 <= numel(d.myargv)
            d.startmap = double(d.myargv{p + 3}(1)) - double('0');
        end
    end
    d.autostart = true;
end

% init subsystems
fprintf('V_Init: allocate screens.\n');
V_Init(d);

fprintf('M_LoadDefaults: Load system defaults.\n');
M_LoadDefaults(d);                          % load before initing other systems

% Check for -file in shareware
if d.modifiedgame
    % These are the lumps that will be checked in IWAD,
    % if any one is not present, execution will be aborted.
    if strcmp(d.gamemode, 'shareware')
        error('doom:D_DoomMain', 'You cannot -file with the shareware version. Register!');
    end
    name = {'e2m1', 'e2m2', 'e2m3', 'e2m4', 'e2m5', 'e2m6', 'e2m7', 'e2m8', 'e2m9', ...
        'e3m1', 'e3m3', 'e3m3', 'e3m4', 'e3m5', 'e3m6', 'e3m7', 'e3m8', 'e3m9', ...
        'dphoof', 'bfgga0', 'heada1', 'cybra1', 'spida1d1'};
    % Check for fake IWAD with right name, but w/o all the lumps of the registered version.
    if strcmp(d.gamemode, 'registered')
        for i = 1:23
            if W_CheckNumForName(d, name{i}) < 0
                error('doom:D_DoomMain', 'This is not the registered version.');
            end
        end
    end
    % C waits for enter here.
    fprintf(['===========================================================================\n' ...
        'ATTENTION:  This version of DOOM has been modified.  If you would like to\n' ...
        'get a copy of the original game, call 1-800-IDGAMES or see the readme file.\n' ...
        '        You will not receive technical support for modified games.\n' ...
        '===========================================================================\n']);
end

% Check and print which version is executed.
switch d.gamemode
    case {'shareware', 'indetermined'}
        fprintf(['===========================================================================\n' ...
            '                                Shareware!\n' ...
            '===========================================================================\n']);
    case {'registered', 'retail', 'commercial'}
        fprintf(['===========================================================================\n' ...
            '                 Commercial product - do not distribute!\n' ...
            '         Please report software piracy to the SPA: 1-800-388-PIR8\n' ...
            '===========================================================================\n']);
end

fprintf('M_Init: Init miscellaneous info.\n');
M_Init(d);

fprintf('R_Init: Init DOOM refresh daemon - ');
R_Init(d);

fprintf('\nP_Init: Init Playloop state.\n');
P_Init(d);

fprintf('I_Init: Setting up machine state.\n');
I_Init(d);

fprintf('D_CheckNetGame: Checking network game status.\n');
D_CheckNetGame(d);

fprintf('S_Init: Setting up sound.\n');
S_Init(d, d.snd_SfxVolume, d.snd_MusicVolume);

fprintf('HU_Init: Setting up heads up display.\n');
HU_Init(d);

fprintf('ST_Init: Init status bar.\n');
ST_Init(d);

d.ui_ready = true;

% start the apropriate game based on parms
p = M_CheckParm(d, '-record');
if p && p < d.myargc - 1
    G_RecordDemo(d, d.myargv{p + 2});
    d.autostart = true;
end

p = M_CheckParm(d, '-playdemo');
if p && p < d.myargc - 1
    d.singledemo = true;                    % quit after one demo
    G_DeferedPlayDemo(d, d.myargv{p + 2});
    return;                                 % C goes into D_DoomLoop
end

p = M_CheckParm(d, '-timedemo');
if p && p < d.myargc - 1
    G_TimeDemo(d, d.myargv{p + 2});
    return;                                 % C goes into D_DoomLoop
end

p = M_CheckParm(d, '-loadgame');
if p && p < d.myargc - 1
    if M_CheckParm(d, '-cdrom')
        file = sprintf('c:\\doomdata\\doomsav%c.dsg', d.myargv{p + 2}(1));
    else
        file = fullfile(d.savedir, sprintf('doomsav%c.dsg', d.myargv{p + 2}(1)));
    end
    G_LoadGame(d, file);
end

if d.gameaction ~= E.ga_loadgame
    if d.autostart || d.netgame
        G_InitNew(d, d.startskill, d.startepisode, d.startmap);
    else
        D_StartTitle(d);                    % start up intro loop
    end
end
end

function v = cAtoi(s)
% C's atoi: the leading number, or 0.
v = sscanf(s, '%d', 1);
if isempty(v), v = 0; end
end
