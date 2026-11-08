function r = P_TraverseIntercepts(d, func, maxfrac)
%P_TRAVERSEINTERCEPTS  Calls func(d, k) on the intercepts, nearest first.
%   Returns true if the traverser function returns true for all lines.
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
