function G_DeferedPlayDemo(d, name)
%G_DEFEREDPLAYDEMO  Play a demo from the next tic.
d.defdemoname = name;
d.gameaction = d.E.ga_playdemo;
end
