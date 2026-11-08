function AM_clearMarks(d)
%AM_CLEARMARKS  No marks on the map.
d.markpoints_x(:) = -1;     % means empty
d.markpointnum = 0;
end
