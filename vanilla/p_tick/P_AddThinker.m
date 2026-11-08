function P_AddThinker(d, t, func)
%P_ADDTHINKER  Add a thinker at the end of the list. FUNC is a d.E.TH_* value.
d.th_func(t) = func;
last = d.th_prev(1);
d.th_next(last) = t;
d.th_next(t) = 1;
d.th_prev(t) = last;
d.th_prev(1) = t;
end
