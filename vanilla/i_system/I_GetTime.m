function t = I_GetTime(d)
%I_GETTIME  The clock in tics of 1/35 second. With d.fakeclock, one more on every call.
if d.fakeclock
    t = d.i_faketime;
    d.i_faketime = t + 1;
else
    if isempty(d.i_basetime), d.i_basetime = tic; end
    t = floor(toc(d.i_basetime) * 35);
end
end
