function WI_Ticker(d)
%WI_TICKER  Updates stuff each tick.
% counter for general background animation

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.wi.bcnt = d.wi.bcnt + 1;

if d.wi.bcnt == 1
    % intermission music
    if strcmp(d.gamemode, 'commercial')
        S_ChangeMusic(d, d.E.mus_dm2int, true);
    else
        S_ChangeMusic(d, d.E.mus_inter, true);
    end
end

WI_checkForAccelerate(d);

switch d.wi.state
    case 0                                  % StatCount
        if d.deathmatch
            WI_updateDeathmatchStats(d);
        elseif d.netgame
            WI_updateNetgameStats(d);
        else
            WI_updateStats(d);
        end
    case 1                                  % ShowNextLoc
        WI_updateShowNextLoc(d);
    case -1                                 % NoState
        WI_updateNoState(d);
end
end

function WI_checkForAccelerate(d)
% check for button presses to skip delays
E = d.E;
for i = 1:4
    if d.playeringame(i)
        if bitand(d.cmd_buttons(i), E.BT_ATTACK)
            if ~d.pl_attackdown(i)
                d.wi.acceleratestage = 1;
            end
            d.pl_attackdown(i) = 1;
        else
            d.pl_attackdown(i) = 0;
        end
        if bitand(d.cmd_buttons(i), E.BT_USE)
            if ~d.pl_usedown(i)
                d.wi.acceleratestage = 1;
            end
            d.pl_usedown(i) = 1;
        else
            d.pl_usedown(i) = 0;
        end
    end
end
end

function WI_updateAnimatedBack(d)
if strcmp(d.gamemode, 'commercial')
    return;
end
e = d.wminfo.epsd;
if e > 2
    return;
end
wi = d.wi;
A = wi.anims{e + 1};
bcnt = wi.bcnt;
for i = 1:numel(A)
    if bcnt == A(i).nexttic
        switch A(i).type
            case wi.ANIM_ALWAYS
                A(i).ctr = A(i).ctr + 1;
                if A(i).ctr >= A(i).nanims, A(i).ctr = 0; end
                A(i).nexttic = bcnt + A(i).period;
            case wi.ANIM_RANDOM
                A(i).ctr = A(i).ctr + 1;
                if A(i).ctr == A(i).nanims
                    A(i).ctr = -1;
                    A(i).nexttic = bcnt + A(i).data2 + mod(M_Random(d), A(i).data1);
                else
                    A(i).nexttic = bcnt + A(i).period;
                end
            case wi.ANIM_LEVEL
                % gawd-awful hack for level anims
                if ~(wi.state == 0 && i - 1 == 7) && d.wminfo.next == A(i).data1
                    A(i).ctr = A(i).ctr + 1;
                    if A(i).ctr == A(i).nanims, A(i).ctr = A(i).ctr - 1; end
                    A(i).nexttic = bcnt + A(i).period;
                end
        end
    end
end
d.wi.anims{e + 1} = A;
end

function WI_End(d) %#ok<INUSD>
% WI_unloadData only tells the zone memory the pictures may go.
end

function WI_initNoState(d)
d.wi.state = -1;                            % NoState
d.wi.acceleratestage = 0;
d.wi.cnt = 10;
end

function WI_updateNoState(d)
WI_updateAnimatedBack(d);
d.wi.cnt = d.wi.cnt - 1;
if ~d.wi.cnt
    WI_End(d);
    G_WorldDone(d);
end
end

function WI_initShowNextLoc(d)
d.wi.state = 1;                             % ShowNextLoc
d.wi.acceleratestage = 0;
d.wi.cnt = 4 * d.E.TICRATE;                 % SHOWNEXTLOCDELAY
WI_initAnimatedBack(d);
end

function WI_updateShowNextLoc(d)
WI_updateAnimatedBack(d);
d.wi.cnt = d.wi.cnt - 1;
if ~d.wi.cnt || d.wi.acceleratestage
    WI_initNoState(d);
else
    d.wi.snl_pointeron = bitand(d.wi.cnt, 31) < 20;
end
end

function WI_updateDeathmatchStats(d)
E = d.E;
WI_updateAnimatedBack(d);

if d.wi.acceleratestage && d.wi.dm_state ~= 4
    d.wi.acceleratestage = 0;
    for i = 1:4
        if d.playeringame(i)
            for j = 1:4
                if d.playeringame(j)
                    d.wi.dm_frags(i, j) = d.wminfo.plyr(i).frags(j);
                end
            end
            d.wi.dm_totals(i) = WI_fragSum(d, i);
        end
    end
    S_StartSound(d, 0, E.sfx_barexp);
    d.wi.dm_state = 4;
end

if d.wi.dm_state == 2
    if ~bitand(d.wi.bcnt, 3)
        S_StartSound(d, 0, E.sfx_pistol);
    end
    stillticking = false;
    for i = 1:4
        if d.playeringame(i)
            for j = 1:4
                if d.playeringame(j) && d.wi.dm_frags(i, j) ~= d.wminfo.plyr(i).frags(j)
                    if d.wminfo.plyr(i).frags(j) < 0
                        d.wi.dm_frags(i, j) = d.wi.dm_frags(i, j) - 1;
                    else
                        d.wi.dm_frags(i, j) = d.wi.dm_frags(i, j) + 1;
                    end
                    if d.wi.dm_frags(i, j) > 99
                        d.wi.dm_frags(i, j) = 99;
                    end
                    if d.wi.dm_frags(i, j) < -99
                        d.wi.dm_frags(i, j) = -99;
                    end
                    stillticking = true;
                end
            end
            d.wi.dm_totals(i) = WI_fragSum(d, i);
            if d.wi.dm_totals(i) > 99
                d.wi.dm_totals(i) = 99;
            end
            if d.wi.dm_totals(i) < -99
                d.wi.dm_totals(i) = -99;
            end
        end
    end
    if ~stillticking
        S_StartSound(d, 0, E.sfx_barexp);
        d.wi.dm_state = d.wi.dm_state + 1;
    end
elseif d.wi.dm_state == 4
    if d.wi.acceleratestage
        S_StartSound(d, 0, E.sfx_slop);
        if strcmp(d.gamemode, 'commercial')
            WI_initNoState(d);
        else
            WI_initShowNextLoc(d);
        end
    end
elseif bitand(d.wi.dm_state, 1)
    d.wi.cnt_pause = d.wi.cnt_pause - 1;
    if ~d.wi.cnt_pause
        d.wi.dm_state = d.wi.dm_state + 1;
        d.wi.cnt_pause = E.TICRATE;
    end
end
end

function WI_updateNetgameStats(d)
E = d.E;
WI_updateAnimatedBack(d);
plrs = d.wminfo.plyr;
wbs = d.wminfo;

if d.wi.acceleratestage && d.wi.ng_state ~= 10
    d.wi.acceleratestage = 0;
    for i = 1:4
        if ~d.playeringame(i)
            continue;
        end
        d.wi.cnt_kills(i) = fix((plrs(i).skills * 100) / wbs.maxkills);
        d.wi.cnt_items(i) = fix((plrs(i).sitems * 100) / wbs.maxitems);
        d.wi.cnt_secret(i) = fix((plrs(i).ssecret * 100) / wbs.maxsecret);
        if d.wi.dofrags
            d.wi.cnt_frags(i) = WI_fragSum(d, i);
        end
    end
    S_StartSound(d, 0, E.sfx_barexp);
    d.wi.ng_state = 10;
end

if d.wi.ng_state == 2
    if ~bitand(d.wi.bcnt, 3)
        S_StartSound(d, 0, E.sfx_pistol);
    end
    stillticking = false;
    for i = 1:4
        if ~d.playeringame(i)
            continue;
        end
        d.wi.cnt_kills(i) = d.wi.cnt_kills(i) + 2;
        if d.wi.cnt_kills(i) >= fix((plrs(i).skills * 100) / wbs.maxkills)
            d.wi.cnt_kills(i) = fix((plrs(i).skills * 100) / wbs.maxkills);
        else
            stillticking = true;
        end
    end
    if ~stillticking
        S_StartSound(d, 0, E.sfx_barexp);
        d.wi.ng_state = d.wi.ng_state + 1;
    end
elseif d.wi.ng_state == 4
    if ~bitand(d.wi.bcnt, 3)
        S_StartSound(d, 0, E.sfx_pistol);
    end
    stillticking = false;
    for i = 1:4
        if ~d.playeringame(i)
            continue;
        end
        d.wi.cnt_items(i) = d.wi.cnt_items(i) + 2;
        if d.wi.cnt_items(i) >= fix((plrs(i).sitems * 100) / wbs.maxitems)
            d.wi.cnt_items(i) = fix((plrs(i).sitems * 100) / wbs.maxitems);
        else
            stillticking = true;
        end
    end
    if ~stillticking
        S_StartSound(d, 0, E.sfx_barexp);
        d.wi.ng_state = d.wi.ng_state + 1;
    end
elseif d.wi.ng_state == 6
    if ~bitand(d.wi.bcnt, 3)
        S_StartSound(d, 0, E.sfx_pistol);
    end
    stillticking = false;
    for i = 1:4
        if ~d.playeringame(i)
            continue;
        end
        d.wi.cnt_secret(i) = d.wi.cnt_secret(i) + 2;
        if d.wi.cnt_secret(i) >= fix((plrs(i).ssecret * 100) / wbs.maxsecret)
            d.wi.cnt_secret(i) = fix((plrs(i).ssecret * 100) / wbs.maxsecret);
        else
            stillticking = true;
        end
    end
    if ~stillticking
        S_StartSound(d, 0, E.sfx_barexp);
        d.wi.ng_state = d.wi.ng_state + 1 + 2 * double(~d.wi.dofrags);
    end
elseif d.wi.ng_state == 8
    if ~bitand(d.wi.bcnt, 3)
        S_StartSound(d, 0, E.sfx_pistol);
    end
    stillticking = false;
    for i = 1:4
        if ~d.playeringame(i)
            continue;
        end
        d.wi.cnt_frags(i) = d.wi.cnt_frags(i) + 1;
        fsum = WI_fragSum(d, i);
        if d.wi.cnt_frags(i) >= fsum
            d.wi.cnt_frags(i) = fsum;
        else
            stillticking = true;
        end
    end
    if ~stillticking
        S_StartSound(d, 0, E.sfx_pldeth);
        d.wi.ng_state = d.wi.ng_state + 1;
    end
elseif d.wi.ng_state == 10
    if d.wi.acceleratestage
        S_StartSound(d, 0, E.sfx_sgcock);
        if strcmp(d.gamemode, 'commercial')
            WI_initNoState(d);
        else
            WI_initShowNextLoc(d);
        end
    end
elseif bitand(d.wi.ng_state, 1)
    d.wi.cnt_pause = d.wi.cnt_pause - 1;
    if ~d.wi.cnt_pause
        d.wi.ng_state = d.wi.ng_state + 1;
        d.wi.cnt_pause = E.TICRATE;
    end
end
end

function WI_updateStats(d)
E = d.E;
WI_updateAnimatedBack(d);
wbs = d.wminfo;
plr = wbs.plyr(d.wi.me + 1);
kills = fix((plr.skills * 100) / wbs.maxkills);
items = fix((plr.sitems * 100) / wbs.maxitems);
secret = fix((plr.ssecret * 100) / wbs.maxsecret);
stime = fix(plr.stime / E.TICRATE);
par = fix(wbs.partime / E.TICRATE);

if d.wi.acceleratestage && d.wi.sp_state ~= 10
    d.wi.acceleratestage = 0;
    d.wi.cnt_kills(1) = kills;
    d.wi.cnt_items(1) = items;
    d.wi.cnt_secret(1) = secret;
    d.wi.cnt_time = stime;
    d.wi.cnt_par = par;
    S_StartSound(d, 0, E.sfx_barexp);
    d.wi.sp_state = 10;
end

s = d.wi.sp_state;
if s == 2
    d.wi.cnt_kills(1) = d.wi.cnt_kills(1) + 2;
    if ~bitand(d.wi.bcnt, 3)
        S_StartSound(d, 0, E.sfx_pistol);
    end
    if d.wi.cnt_kills(1) >= kills
        d.wi.cnt_kills(1) = kills;
        S_StartSound(d, 0, E.sfx_barexp);
        d.wi.sp_state = s + 1;
    end
elseif s == 4
    d.wi.cnt_items(1) = d.wi.cnt_items(1) + 2;
    if ~bitand(d.wi.bcnt, 3)
        S_StartSound(d, 0, E.sfx_pistol);
    end
    if d.wi.cnt_items(1) >= items
        d.wi.cnt_items(1) = items;
        S_StartSound(d, 0, E.sfx_barexp);
        d.wi.sp_state = s + 1;
    end
elseif s == 6
    d.wi.cnt_secret(1) = d.wi.cnt_secret(1) + 2;
    if ~bitand(d.wi.bcnt, 3)
        S_StartSound(d, 0, E.sfx_pistol);
    end
    if d.wi.cnt_secret(1) >= secret
        d.wi.cnt_secret(1) = secret;
        S_StartSound(d, 0, E.sfx_barexp);
        d.wi.sp_state = s + 1;
    end
elseif s == 8
    if ~bitand(d.wi.bcnt, 3)
        S_StartSound(d, 0, E.sfx_pistol);
    end
    d.wi.cnt_time = d.wi.cnt_time + 3;
    if d.wi.cnt_time >= stime
        d.wi.cnt_time = stime;
    end
    d.wi.cnt_par = d.wi.cnt_par + 3;
    if d.wi.cnt_par >= par
        d.wi.cnt_par = par;
        if d.wi.cnt_time >= stime
            S_StartSound(d, 0, E.sfx_barexp);
            d.wi.sp_state = s + 1;
        end
    end
elseif s == 10
    if d.wi.acceleratestage
        S_StartSound(d, 0, E.sfx_sgcock);
        if strcmp(d.gamemode, 'commercial')
            WI_initNoState(d);
        else
            WI_initShowNextLoc(d);
        end
    end
elseif bitand(s, 1)
    d.wi.cnt_pause = d.wi.cnt_pause - 1;
    if ~d.wi.cnt_pause
        d.wi.sp_state = s + 1;
        d.wi.cnt_pause = E.TICRATE;
    end
end
end
