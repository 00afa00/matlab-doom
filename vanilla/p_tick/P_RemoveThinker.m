function P_RemoveThinker(d, t)
%P_REMOVETHINKER  Deallocation is lazy: it happens when the thinker's turn comes up.
d.th_func(t) = -1;
end
