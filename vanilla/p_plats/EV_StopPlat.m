function EV_StopPlat(d, line)
%EV_STOPPLAT  Put the moving plats of a line's tag in stasis.
for j = 1:d.E.MAXPLATS
    pl = d.activeplats(j);
    if pl ~= 0 && d.th_data{pl}.status ~= d.E.in_stasis && d.th_data{pl}.tag == d.ln_tag(line)
        d.th_data{pl}.oldstatus = d.th_data{pl}.status;
        d.th_data{pl}.status = d.E.in_stasis;
        d.th_func(pl) = 0;
    end
end
end
