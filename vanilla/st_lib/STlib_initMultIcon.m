function i = STlib_initMultIcon(d, x, y, il, inum, on) %#ok<INUSL>
%STLIB_INITMULTICON  A widget showing one of several pictures. il has their lump numbers.
i = struct('x', x, 'y', y, 'oldinum', -1, 'inum', inum, 'on', on, 'p', il);
end
