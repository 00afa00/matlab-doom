function WI_Start(d)
%WI_START  Setup for an intermission screen, from d.wminfo.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

WI_initVariables(d);
WI_loadData(d);
if d.deathmatch
    WI_initDeathmatchStats(d);
elseif d.netgame
    WI_initNetgameStats(d);
else
    WI_initStats(d);
end
end

function WI_initVariables(d)
if ~isfield(d.wi, 'state')
    d.wi = WI_tables(d);
end
wi = d.wi;
wi.acceleratestage = 0;
wi.cnt = 0;
wi.bcnt = 0;
wi.firstrefresh = 1;
wbs = d.wminfo;
wi.me = wbs.pnum;
if ~wbs.maxkills, wbs.maxkills = 1; end
if ~wbs.maxitems, wbs.maxitems = 1; end
if ~wbs.maxsecret, wbs.maxsecret = 1; end
if ~strcmp(d.gamemode, 'retail') && wbs.epsd > 2
    wbs.epsd = wbs.epsd - 3;
end
d.wminfo = wbs;
d.wi = wi;
end

function wi = WI_tables(d)
% Statics of wi_stuff.c, zero until they are used.
wi = struct('state', 0, 'acceleratestage', 0, 'me', 0, 'cnt', 0, 'bcnt', 0, 'firstrefresh', 0, ...
    'cnt_kills', zeros(1, 4), 'cnt_items', zeros(1, 4), 'cnt_secret', zeros(1, 4), 'cnt_frags', zeros(1, 4), ...
    'cnt_time', 0, 'cnt_par', 0, 'cnt_pause', 0, 'NUMCMAPS', 0, 'snl_pointeron', false, ...
    'dm_state', 0, 'dm_frags', zeros(4, 4), 'dm_totals', zeros(1, 4), 'dofrags', 0, 'ng_state', 0, 'sp_state', 0);
% lnodes(episode + 1, map + 1, :) is x y.
wi.lnodes = cat(3, [185 148 69 209 116 166 71 135 71; 254 97 188 128 214 133 208 148 235; ...
    156 48 174 265 130 279 198 140 281; zeros(1, 9)], ...
    [164 143 122 102 89 55 56 29 24; 25 50 64 78 92 130 136 140 158; ...
    168 154 95 75 48 23 48 25 136; zeros(1, 9)]);
always = 0;
level = 2;
t3 = fix(d.E.TICRATE / 3);
t4 = fix(d.E.TICRATE / 4);
wi.ANIM_ALWAYS = always;
wi.ANIM_RANDOM = 1;
wi.ANIM_LEVEL = level;
wi.anims = {anims([always t3 3 224 104 0; always t3 3 184 160 0; always t3 3 112 136 0; always t3 3 72 112 0; ...
    always t3 3 88 96 0; always t3 3 64 48 0; always t3 3 192 40 0; always t3 3 136 16 0; ...
    always t3 3 80 16 0; always t3 3 64 24 0]), ...
    anims([level t3 1 128 136 1; level t3 1 128 136 2; level t3 1 128 136 3; level t3 1 128 136 4; ...
    level t3 1 128 136 5; level t3 1 128 136 6; level t3 1 128 136 7; level t3 3 192 144 8; level t3 1 128 136 8]), ...
    anims([always t3 3 104 168 0; always t3 3 40 136 0; always t3 3 160 96 0; always t3 3 104 80 0; ...
    always t3 3 120 32 0; always t4 3 40 0 0])};
end

function a = anims(r)
a = struct('type', num2cell(r(:, 1)), 'period', num2cell(r(:, 2)), 'nanims', num2cell(r(:, 3)), ...
    'x', num2cell(r(:, 4)), 'y', num2cell(r(:, 5)), 'data1', num2cell(r(:, 6)), 'data2', 0, ...
    'p', {[]}, 'nexttic', 0, 'lastdrawn', 0, 'ctr', 0, 'state', 0);
end

function WI_loadData(d)
wi = d.wi;
wbs = d.wminfo;
commercial = strcmp(d.gamemode, 'commercial');
if commercial
    name = 'INTERPIC';
else
    name = sprintf('WIMAP%d', wbs.epsd);
end
if strcmp(d.gamemode, 'retail') && wbs.epsd == 3
    name = 'INTERPIC';
end

% background
V_DrawPatch(d, 0, 0, 1, name);

if commercial
    wi.NUMCMAPS = 32;
    for i = 0:31
        lnames(i + 1) = W_PatchHeader(d, sprintf('CWILV%02d', i)); %#ok<AGROW>
    end
else
    for i = 0:8
        lnames(i + 1) = W_PatchHeader(d, sprintf('WILV%d%d', wbs.epsd, i)); %#ok<AGROW>
    end
    % you are here, and the alternate
    wi.yah = [W_PatchHeader(d, 'WIURH0'), W_PatchHeader(d, 'WIURH1')];
    % splat
    wi.splat = W_PatchHeader(d, 'WISPLAT');
    if wbs.epsd < 3
        for j = 0:numel(wi.anims{wbs.epsd + 1}) - 1
            a = wi.anims{wbs.epsd + 1}(j + 1);
            for i = 0:a.nanims - 1
                % MONDO HACK!
                if wbs.epsd ~= 1 || j ~= 8
                    % animations
                    a.p(i + 1) = W_GetNumForName(d, sprintf('WIA%d%02d%02d', wbs.epsd, j, i));
                else
                    % HACK ALERT!
                    a.p(i + 1) = wi.anims{2}(5).p(i + 1);
                end
            end
            wi.anims{wbs.epsd + 1}(j + 1) = a;
        end
    end
end
wi.lnames = lnames;

% More hacks on minus sign.
wi.wiminus = W_PatchHeader(d, 'WIMINUS');
for i = 0:9
    % numbers 0-9
    num(i + 1) = W_PatchHeader(d, sprintf('WINUM%d', i)); %#ok<AGROW>
end
wi.num = num;
wi.percent = W_PatchHeader(d, 'WIPCNT');    % percent sign
wi.finished = W_PatchHeader(d, 'WIF');      % "finished"
wi.entering = W_PatchHeader(d, 'WIENTER');  % "entering"
wi.kills = W_PatchHeader(d, 'WIOSTK');      % "kills"
wi.secret = W_PatchHeader(d, 'WIOSTS');     % "scrt"
wi.sp_secret = W_PatchHeader(d, 'WISCRT2'); % "secret"
% Yuck. C's if (french) tests the enum constant, which is not zero, so it is always true.
if d.netgame && ~d.deathmatch
    wi.items = W_PatchHeader(d, 'WIOBJ');
else
    wi.items = W_PatchHeader(d, 'WIOSTI');
end
wi.frags = W_PatchHeader(d, 'WIFRGS');      % "frgs"
wi.colon = W_PatchHeader(d, 'WICOLON');     % ":"
wi.time = W_PatchHeader(d, 'WITIME');       % "time"
wi.sucks = W_PatchHeader(d, 'WISUCKS');     % "sucks"
wi.par = W_PatchHeader(d, 'WIPAR');         % "par"
wi.killers = W_PatchHeader(d, 'WIKILRS');   % "killers" (vertical)
wi.victims = W_PatchHeader(d, 'WIVCTMS');   % "victims" (horiz)
wi.total = W_PatchHeader(d, 'WIMSTT');      % "total"
wi.star = W_PatchHeader(d, 'STFST01');      % your face
wi.bstar = W_PatchHeader(d, 'STFDEAD0');    % dead face
for i = 0:3
    p(i + 1) = W_PatchHeader(d, sprintf('STPB%d', i)); %#ok<AGROW>
    bp(i + 1) = W_PatchHeader(d, sprintf('WIBP%d', i + 1)); %#ok<AGROW>
end
wi.p = p;
wi.bp = bp;
d.wi = wi;
end

function WI_initDeathmatchStats(d)
d.wi.state = 0;                             % StatCount
d.wi.acceleratestage = 0;
d.wi.dm_state = 1;
d.wi.cnt_pause = d.E.TICRATE;
for i = 1:4
    if d.playeringame(i)
        for j = 1:4
            if d.playeringame(j)
                d.wi.dm_frags(i, j) = 0;
            end
        end
        d.wi.dm_totals(i) = 0;
    end
end
WI_initAnimatedBack(d);
end

function WI_initNetgameStats(d)
d.wi.state = 0;                             % StatCount
d.wi.acceleratestage = 0;
d.wi.ng_state = 1;
d.wi.cnt_pause = d.E.TICRATE;
for i = 1:4
    if ~d.playeringame(i)
        continue;
    end
    d.wi.cnt_kills(i) = 0;
    d.wi.cnt_items(i) = 0;
    d.wi.cnt_secret(i) = 0;
    d.wi.cnt_frags(i) = 0;
    d.wi.dofrags = d.wi.dofrags + WI_fragSum(d, i);
end
d.wi.dofrags = double(d.wi.dofrags ~= 0);
WI_initAnimatedBack(d);
end

function WI_initStats(d)
d.wi.state = 0;                             % StatCount
d.wi.acceleratestage = 0;
d.wi.sp_state = 1;
d.wi.cnt_kills(1) = -1;
d.wi.cnt_items(1) = -1;
d.wi.cnt_secret(1) = -1;
d.wi.cnt_time = -1;
d.wi.cnt_par = -1;
d.wi.cnt_pause = d.E.TICRATE;
WI_initAnimatedBack(d);
end
