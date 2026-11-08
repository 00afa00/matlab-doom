function b = STlib_initBinIcon(d, x, y, i, val, on) %#ok<INUSL>
%STLIB_INITBINICON  A widget showing a picture or nothing.
b = struct('x', x, 'y', y, 'oldval', 0, 'val', val, 'on', on, 'p', i);
end
