function P_InitThinkers(d)
%P_INITTHINKERS  An empty thinker list. Id 1 is the list's head and tail.
if d.th_capacity == 0, d.grow(4096); end
d.th_count = 1;
d.th_prev(1) = 1;
d.th_next(1) = 1;
d.th_func(1) = 0;
end
