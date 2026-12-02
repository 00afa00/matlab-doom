function next = wd_nextmap(map, secret)
%WD_NEXTMAP  The map after MAP. SECRET is true for a secret exit. '' ends the game.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if map(1) == 'E'
    e = map(2) - '0';
    m = map(4) - '0';
    returnFromSecret = [4 6 7 3];       % map 9 leads back here in episodes 1 to 4
    if m == 9
        next = sprintf('E%dM%d', e, returnFromSecret(e));
    elseif secret
        next = sprintf('E%dM9', e);
    elseif m < 8
        next = sprintf('E%dM%d', e, m + 1);
    elseif e < 4
        next = sprintf('E%dM1', e + 1);
    else
        next = '';
    end
else
    m = str2double(map(4:5));
    if secret && m == 15
        next = 'MAP31';
    elseif secret && m == 31
        next = 'MAP32';
    elseif m >= 31
        next = 'MAP16';
    elseif m == 30
        next = '';
    else
        next = sprintf('MAP%02d', m + 1);
    end
end
end
