function n = STlib_initNum(d, x, y, pl, num, on, width)
%STLIB_INITNUM  A number widget. pl has the lump numbers of the digits. num and on are
%   function handles of d, standing for C's pointers.
P = W_CachePatch(d, pl(1));
n = struct('x', x, 'y', y, 'oldnum', 0, 'width', width, 'num', num, 'on', on, 'p', pl, ...
    'w', P.width, 'h', P.height);
end
