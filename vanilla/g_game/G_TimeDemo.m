function G_TimeDemo(d, name)
%G_TIMEDEMO  Play a demo as fast as possible and report the time.
d.nodrawers = M_CheckParm(d, '-nodraw') > 0;
d.noblit = M_CheckParm(d, '-noblit') > 0;
d.timingdemo = true;
d.singletics = true;
d.defdemoname = name;
d.gameaction = d.E.ga_playdemo;
end
