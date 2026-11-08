function p = M_CheckParm(d, check)
%M_CHECKPARM  The position of a command line parameter, or 0. myargv{p + 1} is C's myargv[p].
for i = 1:d.myargc - 1
    if strcmpi(check, d.myargv{i + 1})
        p = i;
        return;
    end
end
p = 0;
end
