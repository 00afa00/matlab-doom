function D_StartTitle(d)
%D_STARTTITLE  Start the intro loop.
d.gameaction = d.E.ga_nothing;
d.demosequence = -1;
D_AdvanceDemo(d);
end
