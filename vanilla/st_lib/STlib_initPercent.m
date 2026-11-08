function p = STlib_initPercent(d, x, y, pl, num, on, percent)
%STLIB_INITPERCENT  A number widget of 3 digits with a percent sign.
p = struct('n', STlib_initNum(d, x, y, pl, num, on, 3), 'p', percent);
end
