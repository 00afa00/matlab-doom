function P_ActivateInStasis(d, tag)
%P_ACTIVATEINSTASIS  Restart the plats of a tag that are in stasis.
for i = 1:d.E.MAXPLATS
    pl = d.activeplats(i);
    if pl ~= 0 && d.th_data{pl}.tag == tag && d.th_data{pl}.status == d.E.in_stasis
        d.th_data{pl}.status = d.th_data{pl}.oldstatus;
        d.th_func(pl) = d.E.TH_PLAT;
    end
end
end
