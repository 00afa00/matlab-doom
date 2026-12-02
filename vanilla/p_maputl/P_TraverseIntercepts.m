function r = P_TraverseIntercepts(d, func, maxfrac)
%P_TRAVERSEINTERCEPTS  Calls func(d, k) on the intercepts, nearest first.
%   Returns true if the traverser function returns true for all lines.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

MAXINT = 2147483647;
count = d.ic_count;
in = 0;
while count ~= 0
    count = count - 1;
    dist = MAXINT;
    for scan = 1:d.ic_count
        if d.ic_frac(scan) < dist
            dist = d.ic_frac(scan);
            in = scan;
        end
    end
    if dist > maxfrac
        r = true;   % checked everything in range
        return;
    end
    if ~func(d, in)
        r = false;  % don't bother going farther
        return;
    end
    d.ic_frac(in) = MAXINT;
end
r = true;   % everything was traversed
end
