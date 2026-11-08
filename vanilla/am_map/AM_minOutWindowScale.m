function AM_minOutWindowScale(d)
%AM_MINOUTWINDOWSCALE  Set the window scale to the maximum size.
d.scale_mtof = d.min_scale_mtof;
d.scale_ftom = FixedDiv(65536, d.scale_mtof);
AM_activateNewScale(d);
end
