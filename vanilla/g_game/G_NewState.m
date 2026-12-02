function d = G_NewState(wadPath)
%G_NEWSTATE  The startup shared by the demo test and D_DoomMain.
%   G_NewState(wad) gives the tables, the WAD and the game logic's data, nothing of the
%   renderer or UI, as vd_tracecompare needs. G_NewState() gives only the tables: D_DoomMain
%   finds the WAD and starts the rest.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(fileparts(mfilename('fullpath')));
T = load(fullfile(here, 'data', 'doomdata.mat'));
d = DoomState();
names = fieldnames(T);
for k = 1:numel(names)
    if isprop(d, names{k}), d.(names{k}) = T.(names{k}); end
end
d.finecosine = d.finesine(2049:end);
d.actions = cell(numel(d.actionNames), 1);
for k = 1:numel(d.actionNames)
    d.actions{k} = str2func(d.actionNames{k});
end
d.E = G_MoreEnums(d.E);
d.pl_message = repmat({''}, 4, 1);
plyr = struct('in', false, 'skills', 0, 'sitems', 0, 'ssecret', 0, 'stime', 0, 'frags', zeros(1, 4), 'score', 0);
d.wminfo = struct('epsd', 0, 'didsecret', false, 'last', 0, 'next', 0, 'maxkills', 0, 'maxitems', 0, ...
    'maxsecret', 0, 'maxfrags', 0, 'partime', 0, 'pnum', 0, 'plyr', repmat(plyr, 1, 4));
d.savedir = fullfile(fileparts(here), 'saves');
d.gamestate = d.E.GS_DEMOSCREEN;
d.wipegamestate = d.E.GS_DEMOSCREEN;
d.gameaction = d.E.ga_nothing;
if nargin >= 1 && ~isempty(wadPath)
    d.iwadpath = wadPath;
    W_Init(d, wadPath);
    R_InitData(d);
    P_Init(d);
end
end

function E = G_MoreEnums(E)
% Numbers from doomdef.h, d_event.h and sounds.h.
E.KEY_RIGHTARROW = 174; E.KEY_LEFTARROW = 172; E.KEY_UPARROW = 173; E.KEY_DOWNARROW = 175;
E.KEY_ESCAPE = 27; E.KEY_ENTER = 13; E.KEY_TAB = 9;
E.KEY_F1 = 187; E.KEY_F2 = 188; E.KEY_F3 = 189; E.KEY_F4 = 190; E.KEY_F5 = 191; E.KEY_F6 = 192;
E.KEY_F7 = 193; E.KEY_F8 = 194; E.KEY_F9 = 195; E.KEY_F10 = 196; E.KEY_F11 = 215; E.KEY_F12 = 216;
E.KEY_BACKSPACE = 127; E.KEY_PAUSE = 255; E.KEY_EQUALS = 61; E.KEY_MINUS = 45;
E.KEY_RSHIFT = 182; E.KEY_RCTRL = 157; E.KEY_RALT = 184; E.KEY_LALT = 184;
E.ev_keydown = 0; E.ev_keyup = 1; E.ev_mouse = 2; E.ev_joystick = 3;
E.VERSION = 110; E.TICRATE = 35; E.HU_FONTSTART = 33; E.HU_FONTEND = 95; E.HU_FONTSIZE = 63;
E.FF_FRAMEMASK = 32767; E.SCREENWIDTH = 320; E.SCREENHEIGHT = 200; E.BACKUPTICS = 12;
mus = {'None', 'e1m1', 'e1m2', 'e1m3', 'e1m4', 'e1m5', 'e1m6', 'e1m7', 'e1m8', 'e1m9', 'e2m1', 'e2m2', ...
    'e2m3', 'e2m4', 'e2m5', 'e2m6', 'e2m7', 'e2m8', 'e2m9', 'e3m1', 'e3m2', 'e3m3', 'e3m4', 'e3m5', ...
    'e3m6', 'e3m7', 'e3m8', 'e3m9', 'inter', 'intro', 'bunny', 'victor', 'introa', 'runnin', 'stalks', ...
    'countd', 'betwee', 'doom', 'the_da', 'shawn', 'ddtblu', 'in_cit', 'dead', 'stlks2', 'theda2', ...
    'doom2', 'ddtbl2', 'runni2', 'dead2', 'stlks3', 'romero', 'shawn2', 'messag', 'count2', 'ddtbl3', ...
    'ampie', 'theda3', 'adrian', 'messg2', 'romer2', 'tense', 'shawn3', 'openin', 'evil', 'ultima', ...
    'read_m', 'dm2ttl', 'dm2int'};
for k = 1:numel(mus), E.(['mus_' mus{k}]) = k - 1; end
E.NUMMUSIC = numel(mus);
end
