function r = P_BlockLinesIterator(d, x, y, func)
%P_BLOCKLINESITERATOR  Calls func(d, ln) for the lines of a map block, until it returns false.
%   The validcount flags avoid checking lines marked in multiple mapblocks, so increment
%   validcount before the first call, then make one or more calls.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if x < 0 || y < 0 || x >= d.bmapwidth || y >= d.bmapheight
    r = true;
    return;
end
offset = y * d.bmapwidth + x;
% *(blockmap + offset), with blockmap being blockmaplump + 4. Signed shorts, as in C.
offset = d.blockmaplump(4 + offset + 1);
% blockmaplump[offset], which starts with the 0 before each list: line 0 is checked too.
list = offset + 1;
while d.blockmaplump(list) ~= -1
    ld = d.blockmaplump(list) + 1;
    % a line that has already been checked is skipped
    if d.ln_validcount(ld) ~= d.validcount
        d.ln_validcount(ld) = d.validcount;
        if ~func(d, ld)
            r = false;
            return;
        end
    end
    list = list + 1;
end
r = true;   % everything was checked
end
