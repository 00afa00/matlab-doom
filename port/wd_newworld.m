function W = wd_newworld()
%WD_NEWWORLD  The state of a level that is not stored in the map tables.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

W.movers = wd_newmover();       % moving sectors, see wd_newmover
W.keys = false(1, 3);           % blue, yellow, red
W.msg = '';                     % message on screen, and its seconds left
W.msgT = 0;
W.switchBack = zeros(0, 2);     % line, seconds until the picture flips back
W.exit = 0;                     % 1 normal exit, 2 secret exit
W.crushDamage = 0;              % damage waiting to be applied to the player
W.crushTimer = 0;
W.levelTics = 0;                % game time spent on this level
W.allMap = false;               % computer map picked up
W.sfx = cell(0, 3);             % sounds asked for: lump name, x, y (empty x: the player's own)
end
