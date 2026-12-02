function [M, act] = wd_menu(cmd, M, varargin)
%WD_MENU  The game's menu: pages, moving between them, and drawing them.
%   M = wd_menu('new')                       a menu on its main page
%   [M, act] = wd_menu('key', M, key, ctx)   one key press
%   FB = wd_menu('draw', M, FB, pics, ctx)   the menu drawn over a screen image
%
%   ctx says what is possible now: canSave (true or false), episodes (a list of
%   numbers, empty for a WAD without episodes) and slots (six save descriptions,
%   empty for an empty slot).
%   act.do says what the game must do: '' nothing, 'close', 'new' (act.episode,
%   act.skill), 'load' or 'save' (act.slot), 'quit'. act.sound is a sound to play.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

act = struct('do', '', 'sound', '', 'episode', 0, 'skill', 3, 'slot', 0);
switch cmd
    case 'new'
        M = struct('page', 'main', 'item', 1, 'tic', 0, 'episode', 0, 'note', '');
    case 'key'
        [M, act] = pressKey(M, act, varargin{1}, varargin{2});
    case 'draw'
        M = drawMenu(M, varargin{1}, varargin{2}, varargin{3});
    otherwise
        error('wd_menu:cmd', 'Unknown command %s.', cmd);
end
end

%% ======================= keys =======================
function [M, act] = pressKey(M, act, key, ctx)
n = numel(pageItems(M.page, ctx));
M.note = '';
switch key
    case {'uparrow', 'w'}
        M.item = mod(M.item - 2, n) + 1;
        act.sound = 'DSPSTOP';
    case {'downarrow', 's'}
        M.item = mod(M.item, n) + 1;
        act.sound = 'DSPSTOP';
    case 'escape'
        act.sound = 'DSSWTCHN';
        if strcmp(M.page, 'main')
            act.do = 'close';
        else
            M = openPage(M, 'main');
        end
    case {'return', 'space'}
        [M, act] = choose(M, act, ctx);
end
end

function [M, act] = choose(M, act, ctx)
act.sound = 'DSPISTOL';
switch M.page
    case 'main'
        switch M.item
            case 1
                if isempty(ctx.episodes)
                    M.episode = 0;
                    M = openPage(M, 'skill');
                    M.item = 3;
                else
                    M = openPage(M, 'episode');
                end
            case 2
                M = openPage(M, 'load');
            case 3
                if ctx.canSave
                    M = openPage(M, 'save');
                else
                    M.note = 'YOU CAN ONLY SAVE DURING A LEVEL';
                    act.sound = 'DSOOF';
                end
            case 4
                act.do = 'quit';
        end
    case 'episode'
        M.episode = ctx.episodes(M.item);
        M = openPage(M, 'skill');
        M.item = 3;
    case 'skill'
        act.do = 'new';
        act.episode = M.episode;
        act.skill = M.item;
    case 'load'
        if isempty(ctx.slots{M.item})
            M.note = 'THIS SLOT IS EMPTY';
            act.sound = 'DSOOF';
        else
            act.do = 'load';
            act.slot = M.item;
        end
    case 'save'
        act.do = 'save';
        act.slot = M.item;
end
end

function M = openPage(M, page)
M.page = page;
M.item = 1;
end

function items = pageItems(page, ctx)
switch page
    case 'main'
        items = {'M_NGAME', 'M_LOADG', 'M_SAVEG', 'M_QUITG'};
    case 'episode'
        items = arrayfun(@(e) sprintf('M_EPI%d', e), ctx.episodes, 'UniformOutput', false);
    case 'skill'
        items = {'M_JKILL', 'M_ROUGH', 'M_HURT', 'M_ULTRA', 'M_NMARE'};
    otherwise
        items = cell(1, 6);             % save slots are drawn, not named
end
end

%% ======================= drawing =======================
function FB = drawMenu(M, FB, pics, ctx)
LINE = 16;
switch M.page
    case 'main'
        FB = wd_blit(FB, pics, 'M_DOOM', 94, 2);
        x = 97; y = 64;
    case 'episode'
        FB = wd_blit(FB, pics, 'M_EPISOD', 54, 38);
        x = 48; y = 63;
    case 'skill'
        FB = wd_blit(FB, pics, 'M_NEWG', 96, 14);
        FB = wd_blit(FB, pics, 'M_SKILL', 54, 38);
        x = 48; y = 63;
    case 'load'
        FB = wd_blit(FB, pics, 'M_LOADG', 72, 28);
        x = 80; y = 54;
    case 'save'
        FB = wd_blit(FB, pics, 'M_SAVEG', 72, 28);
        x = 80; y = 54;
end

items = pageItems(M.page, ctx);
for k = 1:numel(items)
    row = y + (k - 1) * LINE;
    if isempty(items{k})
        FB = drawSlot(FB, pics, ctx.slots{k}, x, row);
    else
        FB = wd_blit(FB, pics, items{k}, x, row);
    end
end
skull = sprintf('M_SKULL%d', 1 + mod(floor(M.tic / 8), 2));
FB = wd_blit(FB, pics, skull, x - 32, y - 5 + (M.item - 1) * LINE);
if ~isempty(M.note)
    FB = wd_text(FB, pics, M.note, 60, 170);
end
end

function FB = drawSlot(FB, pics, text, x, y)
FB = wd_blit(FB, pics, 'M_LSLEFT', x - 8, y + 7);
for k = 0:23
    FB = wd_blit(FB, pics, 'M_LSCNTR', x + 8 * k, y + 7);
end
FB = wd_blit(FB, pics, 'M_LSRGHT', x + 8 * 24, y + 7);
if isempty(text), text = 'EMPTY SLOT'; end
FB = wd_text(FB, pics, text, x, y);
end
