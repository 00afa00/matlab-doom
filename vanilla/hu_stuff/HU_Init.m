function HU_Init(d)
%HU_INIT  Load the heads-up font, and make the tables of names.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

S = dstrings();

% hu_stuff.c tests the enum constant french, which is 1, not the language. So this is always the
% French table.
d.shiftxform = french_shiftxform();

% load the heads-up font
HU_FONTSTART = 33;      % '!'
HU_FONTSIZE = 63;       % '_' - '!' + 1
d.hu_font = zeros(1, HU_FONTSIZE);
d.hu_fontwidth = zeros(1, HU_FONTSIZE);
for i = 0:HU_FONTSIZE - 1
    d.hu_font(i + 1) = W_GetNumForName(d, sprintf('STCFN%03d', HU_FONTSTART + i));
    P = W_CachePatch(d, d.hu_font(i + 1));
    d.hu_fontwidth(i + 1) = P.width;
    if i == 0, d.hu_fontheight = P.height; end
end

% DOOM shareware/registered/retail (Ultimate) names.
names = cell(1, 45);
for e = 1:4
    for m = 1:9
        names{(e - 1) * 9 + m} = S.(sprintf('HUSTR_E%dM%d', e, m));
    end
end
for k = 37:45
    names{k} = 'NEWLEVEL';
end
d.mapnames = names;

% DOOM 2, Plutonia and TNT names.
d.mapnames2 = cell(1, 32);
d.mapnamesp = cell(1, 32);
d.mapnamest = cell(1, 32);
for k = 1:32
    d.mapnames2{k} = S.(sprintf('HUSTR_%d', k));
    d.mapnamesp{k} = S.(sprintf('PHUSTR_%d', k));
    d.mapnamest{k} = S.(sprintf('THUSTR_%d', k));
end

% M_LoadDefaults has them already when D_DoomMain runs, perhaps from the config file.
if isempty(d.chat_macros)
    d.chat_macros = cell(1, 10);
    for k = 0:9
        d.chat_macros{k + 1} = S.(sprintf('HUSTR_CHATMACRO%d', k));
    end
end
d.player_names = {S.HUSTR_PLRGREEN, S.HUSTR_PLRINDIGO, S.HUSTR_PLRBROWN, S.HUSTR_PLRRED};
end

function t = french_shiftxform()
% Indexed by the character code + 1. The comments in C say which key each stands for.
t = [0:31, ...
    double(' !"#$%&'), ...
    double('"'), ...            % shift-'
    double('()*+'), ...
    double('?'), ...            % shift-,
    double('_'), ...            % shift--
    double('>'), ...            % shift-.
    double('?'), ...            % shift-/
    double('0123456789'), ...   % shift-0 to shift-9
    double('/'), ...
    double('.'), ...            % shift-;
    double('<'), ...
    double('+'), ...            % shift-=
    double('>?@'), ...
    double('ABCDEFGHIJKLMNOPQRSTUVWXYZ'), ...
    double('['), ...            % shift-[
    double('!'), ...            % shift-backslash - OH MY GOD DOES WATCOM SUCK
    double(']'), ...            % shift-]
    double('"_'), ...
    double(''''), ...           % shift-`
    double('ABCDEFGHIJKLMNOPQRSTUVWXYZ'), ...
    double('{|}~'), 127];
end
