function ST_Init(d)
%ST_INIT  Load the status bar's pictures and its cheat sequences, once. screens[4] is d.scr4.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.lu_palette = W_GetNumForName(d, 'PLAYPAL');
ST_loadGraphics(d);
ST_initCheats(d);
end

function ST_loadGraphics(d)
% Load the numbers, tall and short
d.st_tallnum = zeros(1, 10);
d.st_shortnum = zeros(1, 10);
for i = 0:9
    d.st_tallnum(i + 1) = W_GetNumForName(d, sprintf('STTNUM%d', i));
    d.st_shortnum(i + 1) = W_GetNumForName(d, sprintf('STYSNUM%d', i));
end

% Load percent key.
d.st_tallpercent = W_GetNumForName(d, 'STTPRCNT');

% key cards
d.st_keys = zeros(1, 6);
for i = 0:5
    d.st_keys(i + 1) = W_GetNumForName(d, sprintf('STKEYS%d', i));
end

% arms background
d.st_armsbg = W_GetNumForName(d, 'STARMS');

% arms ownership widgets: gray number, yellow number
d.st_arms = zeros(6, 2);
for i = 0:5
    d.st_arms(i + 1, 1) = W_GetNumForName(d, sprintf('STGNUM%d', i + 2));
    d.st_arms(i + 1, 2) = d.st_shortnum(i + 2 + 1);
end

% face backgrounds for different color players
d.st_faceback = W_GetNumForName(d, sprintf('STFB%d', d.consoleplayer - 1));

% status bar background bits
d.st_sbar = W_GetNumForName(d, 'STBAR');

% face states
faces = zeros(1, 42);
facenum = 0;
for i = 0:4
    for j = 0:2
        facenum = facenum + 1;
        faces(facenum) = W_GetNumForName(d, sprintf('STFST%d%d', i, j));
    end
    faces(facenum + 1) = W_GetNumForName(d, sprintf('STFTR%d0', i));    % turn right
    faces(facenum + 2) = W_GetNumForName(d, sprintf('STFTL%d0', i));    % turn left
    faces(facenum + 3) = W_GetNumForName(d, sprintf('STFOUCH%d', i));   % ouch!
    faces(facenum + 4) = W_GetNumForName(d, sprintf('STFEVL%d', i));    % evil grin ;)
    faces(facenum + 5) = W_GetNumForName(d, sprintf('STFKILL%d', i));   % pissed off
    facenum = facenum + 5;
end
faces(facenum + 1) = W_GetNumForName(d, 'STFGOD0');
faces(facenum + 2) = W_GetNumForName(d, 'STFDEAD0');
d.st_faces = faces;
end

function ST_initCheats(d)
% Massive bunches of cheat shit to keep it from being easy to figure them out. Yeah, right...
d.cheat_mus = seq([178 38 182 174 234 1 0 0 255]);
d.cheat_choppers = seq([178 38 226 50 246 42 42 166 106 234 255]);      % id...
d.cheat_god = seq([178 38 38 170 38 255]);                              % iddqd
d.cheat_ammo = seq([178 38 242 102 162 255]);                           % idkfa
d.cheat_ammonokey = seq([178 38 102 162 255]);                          % idfa
d.cheat_noclip = seq([178 38 234 42 178 234 42 246 42 38 255]);         % idspispopd
d.cheat_commercial_noclip = seq([178 38 226 54 178 42 255]);            % idclip
power = {[178 38 98 166 50 246 54 38 110 255], ...                      % beholdv
    [178 38 98 166 50 246 54 38 234 255], ...                           % beholds
    [178 38 98 166 50 246 54 38 178 255], ...                           % beholdi
    [178 38 98 166 50 246 54 38 106 255], ...                           % beholdr
    [178 38 98 166 50 246 54 38 162 255], ...                           % beholda
    [178 38 98 166 50 246 54 38 54 255], ...                            % beholdl
    [178 38 98 166 50 246 54 38 255 0]};                                % behold
c = seq(power{1});
for k = 2:7
    c(k) = seq(power{k});
end
d.cheat_powerup = c;
d.cheat_clev = seq([178 38 226 54 166 110 1 0 0 255]);                  % idclev
d.cheat_mypos = seq([178 38 182 186 42 246 234 255]);                   % idmypos
end

function c = seq(bytes)
c = struct('sequence', uint8(bytes), 'p', 0);
end
