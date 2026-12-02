function P_GiveCard(d, p, card)
%P_GIVECARD  Give a key card. card is the C number.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.pl_cards(p, card + 1)
    return;
end

d.pl_bonuscount(p) = 6;    % BONUSADD
d.pl_cards(p, card + 1) = 1;
end
